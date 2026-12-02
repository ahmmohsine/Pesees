namespace Pesees.Api.Consultation.Models;

public sealed record Sensor(int Id, string Code, string Libelle, bool Actif);

public sealed record Weighing(int Id, string Code, string Libelle, decimal Poids, DateTime DateMesure);

public sealed record SensorStatistics(int NbPesees, decimal? PoidsMin, decimal? PoidsMax, decimal? PoidsMoyen);