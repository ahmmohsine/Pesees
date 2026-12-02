CREATE PROCEDURE [ConsultationSchema].[CSP_GetDernierePesee]
	@CodeCapteur NVARCHAR(20)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP (1) p.Id, c.Code, c.Libelle, p.Poids, p.DateMesure
	FROM dbo.Pesee p
	JOIN dbo.Capteur c ON p.CapteurId = c.Id
	WHERE c.Code = @CodeCapteur
	ORDER BY p.DateMesure DESC, p.Id DESC;
END