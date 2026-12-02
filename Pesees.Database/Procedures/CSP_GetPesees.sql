CREATE PROCEDURE [ConsultationSchema].[CSP_GetPesees]
	@CodeCapteur NVARCHAR(20) = NULL,
	@DateDebut   DATETIME2(0) = NULL,
	@DateFin     DATETIME2(0) = NULL
AS
BEGIN
	SET NOCOUNT ON;

	SELECT p.Id, c.Code, c.Libelle, p.Poids, p.DateMesure
	FROM dbo.Pesee p
	JOIN dbo.Capteur c ON p.CapteurId = c.Id
	WHERE (@CodeCapteur IS NULL OR c.Code = @CodeCapteur)
	  AND (@DateDebut   IS NULL OR p.DateMesure >= @DateDebut)
	  AND (@DateFin     IS NULL OR p.DateMesure <= @DateFin)
	ORDER BY p.DateMesure DESC, p.Id DESC;
END