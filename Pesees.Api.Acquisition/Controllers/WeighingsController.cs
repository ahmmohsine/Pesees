using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Pesees.Api.Acquisition.Models;
using System.Data.Common;
using Tools.Database;

namespace Pesees.Api.Acquisition.Controllers
{
    [Route("api/pesees")]
    [ApiController]
    public class WeighingsController(DbConnection connection) : ControllerBase
    {

        private const int RaiserrorNumber = 50000;

        [HttpPost]
        [ProducesResponseType(StatusCodes.Status201Created)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        public IActionResult Create(CreatePeseeRequest request)
        {
            try
            {
                int id = connection.ExecuteScalar<int>(
                    "AcquisitionSchema.CSP_AjoutPesee",
                    new { request.CodeCapteur, request.Poids, request.DateMesure });

                return StatusCode(StatusCodes.Status201Created, new { id });
            }
            catch (SqlException exception) when (exception.Number == RaiserrorNumber)
            {
                return Problem(
                    statusCode: StatusCodes.Status400BadRequest,
                    title: "Pesée refusée",
                    detail: exception.Message);
            }
        }
    }
}
