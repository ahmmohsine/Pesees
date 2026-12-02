CREATE PROCEDURE [ConsultationSchema].[CSP_GetPesees]
	@CodeCapteur NVARCHAR(20) =Null,
	@DateDebut DATETIME2(0)=Null,
	@DateFin DATETIME2(0)=Null
AS
	SELECT p.Id, c.Code, c.Libelle, p.Poids, p.DateMesure
	FROM Pesee p
	JOIN Capteur c ON p.CapteurId = c.Id
	WHERE c.Code = @CodeCapteur
	AND (@DateDebut IS NULL OR p.DateMesure >= @DateDebut)
	AND (@DateFin IS NULL OR p.DateMesure <= @DateFin)
	ORDER BY p.DateMesure DESC
RETURN 0
