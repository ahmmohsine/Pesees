using Microsoft.AspNetCore.Mvc;
using Pesees.Api.Consultation.Models;
using System.Data.Common;
using Tools.Database;

namespace Pesees.Api.Consultation.Controllers;

[ApiController]
[Route("api/capteurs")]
public sealed class SensorsController(DbConnection connection) : ControllerBase
{
    [HttpGet]
    public ActionResult<List<Sensor>> GetAll([FromQuery] bool all = false)
        => connection.ExecuteReader("ConsultationSchema.CSP_GetCapteurs", Mappers.ToSensor, new { All = all });

    [HttpGet("{code}/derniere-pesee")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public ActionResult<Weighing> GetLatest(string code)
    {
        Weighing? weighing = connection
            .ExecuteReader("ConsultationSchema.CSP_GetDernierePesee", Mappers.ToWeighing, new { CodeCapteur = code })
            .FirstOrDefault();

        if (weighing is null)
            return Problem(statusCode: StatusCodes.Status404NotFound,
                title: "Aucune pesée",
                detail: $"Aucune pesée trouvée pour le capteur '{code}'.");

        return weighing;
    }

    [HttpGet("{code}/statistiques")]
    public ActionResult<SensorStatistics> GetStatistics(string code, [FromQuery] DateTime? du, [FromQuery] DateTime? au)
        => connection
            .ExecuteReader("ConsultationSchema.CSP_GetStatistiques", Mappers.ToStatistics,
                new { CodeCapteur = code, DateDebut = du, DateFin = au })
            .Single();
}
