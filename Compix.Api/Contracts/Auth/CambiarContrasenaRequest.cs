using System.ComponentModel.DataAnnotations;

namespace Compix.Api.Contracts.Auth;

/// <summary>Credenciales para reemplazar una contraseña temporal.</summary>
public sealed record CambiarContrasenaRequest
{
    [Required]
    public required string ContrasenaActual { get; init; }

    [Required, MinLength(8)]
    public required string NuevaContrasena { get; init; }
}
