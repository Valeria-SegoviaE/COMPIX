using Compix.Api.Authentication;
using Compix.Api.Contracts.Auth;
using Compix.Api.Contracts.Usuarios;
using Compix.Api.Data;
using Dapper;
using Microsoft.AspNetCore.Identity;

namespace Compix.Api.Services;

public sealed class AuthService(
    IMySqlConnectionFactory connectionFactory,
    IPasswordHasher<UsuarioAutenticado> passwordHasher,
    IJwtTokenService tokenService) : IAuthService
{
    private static readonly UsuarioAutenticado UsuarioFicticio =
        new(0, "Invalid user", "invalid@example.invalid", Roles.Soporte, false, false, DateTime.UnixEpoch);
    private static readonly string HashFicticio =
        new PasswordHasher<UsuarioAutenticado>().HashPassword(UsuarioFicticio, Guid.NewGuid().ToString());

    public async Task<LoginResponse?> IniciarSesionAsync(
        LoginRequest request,
        CancellationToken cancellationToken)
    {
        const string sql = """
            SELECT
                id_usuario AS IdUsuario,
                nombre_completo AS NombreCompleto,
                correo AS Correo,
                password_hash AS PasswordHash,
                rol AS Rol,
                activo AS Activo,
                debe_cambiar_contrasena AS DebeCambiarContrasena,
                fecha_creacion AS FechaCreacion
            FROM Usuarios_Sistema
            WHERE correo = @Correo
            LIMIT 1
            """;

        await using var connection = connectionFactory.CreateConnection();
        await connection.OpenAsync(cancellationToken);
        var command = new CommandDefinition(
            sql,
            new { Correo = request.Correo.Trim() },
            cancellationToken: cancellationToken);
        var row = await connection.QuerySingleOrDefaultAsync<UsuarioAuthRow>(command);

        if (row is null)
        {
            passwordHasher.VerifyHashedPassword(UsuarioFicticio, HashFicticio, request.Contrasena);
            return null;
        }

        var user = new UsuarioAutenticado(
            row.IdUsuario,
            row.NombreCompleto,
            row.Correo,
            row.Rol,
            row.Activo,
            row.DebeCambiarContrasena,
            row.FechaCreacion);
        var verification = passwordHasher.VerifyHashedPassword(user, row.PasswordHash, request.Contrasena);

        if (!row.Activo || verification == PasswordVerificationResult.Failed)
        {
            return null;
        }

        if (verification == PasswordVerificationResult.SuccessRehashNeeded)
        {
            var updatedHash = passwordHasher.HashPassword(user, request.Contrasena);
            await connection.ExecuteAsync(new CommandDefinition(
                "UPDATE Usuarios_Sistema SET password_hash = @PasswordHash WHERE id_usuario = @IdUsuario",
                new { PasswordHash = updatedHash, row.IdUsuario },
                cancellationToken: cancellationToken));
        }

        var expiresAt = tokenService.CrearToken(user, out var token);
        var response = new UsuarioResponse(
            user.IdUsuario,
            user.NombreCompleto,
            user.Correo,
            user.Rol,
            user.Activo,
            user.FechaCreacion);
        return new LoginResponse(token, expiresAt, response, user.DebeCambiarContrasena);
    }

    public async Task<LoginResponse?> CambiarContrasenaAsync(
        int idUsuario,
        CambiarContrasenaRequest request,
        CancellationToken cancellationToken)
    {
        const string selectSql = """
            SELECT
                id_usuario AS IdUsuario,
                nombre_completo AS NombreCompleto,
                correo AS Correo,
                password_hash AS PasswordHash,
                rol AS Rol,
                activo AS Activo,
                debe_cambiar_contrasena AS DebeCambiarContrasena,
                fecha_creacion AS FechaCreacion
            FROM Usuarios_Sistema
            WHERE id_usuario = @IdUsuario
            FOR UPDATE
            """;
        const string updateSql = """
            UPDATE Usuarios_Sistema
            SET password_hash = @PasswordHash,
                debe_cambiar_contrasena = FALSE
            WHERE id_usuario = @IdUsuario
              AND activo = TRUE
              AND debe_cambiar_contrasena = TRUE
            """;

        if (request.ContrasenaActual == request.NuevaContrasena)
        {
            return null;
        }

        await using var connection = connectionFactory.CreateConnection();
        await connection.OpenAsync(cancellationToken);
        await using var transaction = await connection.BeginTransactionAsync(cancellationToken);
        var row = await connection.QuerySingleOrDefaultAsync<UsuarioAuthRow>(
            new CommandDefinition(
                selectSql,
                new { IdUsuario = idUsuario },
                transaction,
                cancellationToken: cancellationToken));
        if (row is null || !row.Activo || !row.DebeCambiarContrasena)
        {
            await transaction.RollbackAsync(cancellationToken);
            return null;
        }

        var user = new UsuarioAutenticado(
            row.IdUsuario,
            row.NombreCompleto,
            row.Correo,
            row.Rol,
            row.Activo,
            row.DebeCambiarContrasena,
            row.FechaCreacion);
        if (passwordHasher.VerifyHashedPassword(
                user,
                row.PasswordHash,
                request.ContrasenaActual) == PasswordVerificationResult.Failed)
        {
            await transaction.RollbackAsync(cancellationToken);
            return null;
        }

        var updatedHash = passwordHasher.HashPassword(user, request.NuevaContrasena);
        var updated = await connection.ExecuteAsync(new CommandDefinition(
            updateSql,
            new { PasswordHash = updatedHash, IdUsuario = idUsuario },
            transaction,
            cancellationToken: cancellationToken));
        if (updated != 1)
        {
            await transaction.RollbackAsync(cancellationToken);
            return null;
        }

        await transaction.CommitAsync(cancellationToken);
        var authenticatedUser = user with { DebeCambiarContrasena = false };
        var expiresAt = tokenService.CrearToken(authenticatedUser, out var token);
        var response = new UsuarioResponse(
            authenticatedUser.IdUsuario,
            authenticatedUser.NombreCompleto,
            authenticatedUser.Correo,
            authenticatedUser.Rol,
            authenticatedUser.Activo,
            authenticatedUser.FechaCreacion);
        return new LoginResponse(token, expiresAt, response, false);
    }

    public async Task<UsuarioResponse?> ObtenerPerfilAsync(
        int idUsuario,
        CancellationToken cancellationToken)
    {
        const string sql = """
            SELECT
                id_usuario AS IdUsuario,
                nombre_completo AS NombreCompleto,
                correo AS Correo,
                rol AS Rol,
                activo AS Activo,
                fecha_creacion AS FechaCreacion
            FROM Usuarios_Sistema
            WHERE id_usuario = @IdUsuario AND activo = TRUE
            LIMIT 1
            """;

        await using var connection = connectionFactory.CreateConnection();
        return await connection.QuerySingleOrDefaultAsync<UsuarioResponse>(new CommandDefinition(
            sql,
            new { IdUsuario = idUsuario },
            cancellationToken: cancellationToken));
    }

    private sealed class UsuarioAuthRow
    {
        public int IdUsuario { get; set; }
        public string NombreCompleto { get; set; } = string.Empty;
        public string Correo { get; set; } = string.Empty;
        public string PasswordHash { get; set; } = string.Empty;
        public string Rol { get; set; } = string.Empty;
        public bool Activo { get; set; }
        public bool DebeCambiarContrasena { get; set; }
        public DateTime FechaCreacion { get; set; }
    }
}
