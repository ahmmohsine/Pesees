CREATE PROCEDURE [ConsultationSchema].[CSP_GetCapteurs]
	@All Bit = 0
AS
Select Id, Code, Libelle FROM Capteur Where Actif = 1 OR @All = 1
RETURN 0