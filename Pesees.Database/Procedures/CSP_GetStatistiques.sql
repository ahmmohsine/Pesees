CREATE PROCEDURE [ConsultationSchema].[CSP_GetStatistiques]
	@CodeCapteur NVARCHAR(20) ,
	@DateDebut DATETIME2(0)=Null,
	@DateFin DATETIME2(0)=Null
AS
Select Count(*) as NbPesees, Min(Poids) as PoidsMin, Max(Poids) as PoidsMax, Avg(Poids) as PoidsMoyen
FROM Pesee p
JOIN Capteur c ON p.CapteurId = c.Id
WHERE c.Code = @CodeCapteur
AND (@DateDebut IS NULL OR p.DateMesure >= @DateDebut)
AND (@DateFin IS NULL OR p.DateMesure <= @DateFin)
RETURN 0