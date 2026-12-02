using System.ComponentModel.DataAnnotations;

namespace Pesees.Api.Acquisition.Models;

public sealed class CreatePeseeRequest
{
    [Required(ErrorMessage = "Le code du capteur est obligatoire.")]
    [MaxLength(20, ErrorMessage = "Le code du capteur ne peut pas dépasser 20 caractères.")]
    public string? CodeCapteur { get; set; }

    [Required(ErrorMessage = "Le poids est obligatoire.")]
    [Range(typeof(decimal), "0", "9999999,999", ErrorMessage = "Le poids doit être compris entre 0 et 9 999 999,999 kg.")]
    public decimal? Poids { get; set; }

    [Required(ErrorMessage = "La date de mesure est obligatoire.")]
    public DateTime? DateMesure { get; set; }
}