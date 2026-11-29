using System.ComponentModel.DataAnnotations;

namespace Compix.Api.Contracts.Equipos;

/// <summary>Nuevo estado operativo de un equipo.</summary>
public sealed record CambiarEstadoEquipoRequest
{
    [Required, RegularExpression("^(Activo|En Mantenimiento|Disponible)$")]
    public required string EstadoOperativo { get; init; }
}
