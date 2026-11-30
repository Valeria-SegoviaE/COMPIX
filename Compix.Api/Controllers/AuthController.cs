using System.Security.Claims;
using Compix.Api.Authentication;
using Compix.Api.Contracts.Auth;
using Compix.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Compix.Api.Controllers;

[ApiController]
[Route("api/auth")]
public sealed class AuthController(IAuthService authService) : ControllerBase
{
    /// <summary>Inicia sesión y emite un token JWT para un usuario activo.</summary>
    [HttpPost("login")]
    [AllowAnonymous]
    [ProducesResponseType<LoginResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult> IniciarSesion(
        LoginRequest request,
        CancellationToken cancellationToken)
    {
        var response = await authService.IniciarSesionAsync(request, cancellationToken);
        return response is null ? Unauthorized() : Ok(response);
    }

    /// <summary>Cambia la contraseña temporal y emite un token con acceso completo.</summary>
    [HttpPost("cambiar-contrasena")]
    [Authorize(Policy = AuthorizationPolicies.CambioContrasenaRequerido)]
    [ProducesResponseType<LoginResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<LoginResponse>> CambiarContrasena(
        CambiarContrasenaRequest request,
        CancellationToken cancellationToken)
    {
        if (!int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var idUsuario))
        {
            return Unauthorized();
        }

        var response = await authService.CambiarContrasenaAsync(
            idUsuario,
            request,
            cancellationToken);
        return response is null
            ? BadRequest(new ProblemDetails
            {
                Status = StatusCodes.Status400BadRequest,
                Title = "No se pudo cambiar la contraseña.",
                Detail = "Verifica la contraseña actual y utiliza una contraseña nueva distinta."
            })
            : Ok(response);
    }

    /// <summary>Obtiene el perfil asociado al token JWT actual.</summary>
    [HttpGet("perfil")]
    [Authorize(Policy = AuthorizationPolicies.CambioContrasenaCompletado)]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult> ObtenerPerfil(CancellationToken cancellationToken)
    {
        if (!int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var idUsuario))
        {
            return Unauthorized();
        }

        var profile = await authService.ObtenerPerfilAsync(idUsuario, cancellationToken);
        return profile is null ? Unauthorized() : Ok(profile);
    }
}
