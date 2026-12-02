using System.Data;

namespace Pesees.Api.Consultation.Models;

internal static class Mappers
{
    public static Sensor ToSensor(IDataRecord record) => new(
        (int)record["Id"], (string)record["Code"], (string)record["Libelle"], (bool)record["Actif"]);

    public static Weighing ToWeighing(IDataRecord record) => new(
        (int)record["Id"], (string)record["Code"], (string)record["Libelle"],
        (decimal)record["Poids"], (DateTime)record["DateMesure"]);

    public static SensorStatistics ToStatistics(IDataRecord record) => new(
        (int)record["NbPesees"],
        record["PoidsMin"] as decimal?,
        record["PoidsMax"] as decimal?,
        record["PoidsMoyen"] as decimal?);
}