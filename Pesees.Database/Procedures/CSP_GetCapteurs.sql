CREATE PROCEDURE [ConsultationSchema].[CSP_GetCapteurs]
	@All BIT = 0
AS
BEGIN
	SET NOCOUNT ON;

	SELECT Id, Code, Libelle, Actif
	FROM dbo.Capteur
	WHERE Actif = 1 OR @All = 1
	ORDER BY Code;
END