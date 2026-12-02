CREATE PROCEDURE [ConsultationSchema].[CSP_GetDernierePesee]
	@CodeCapteur NVARCHAR(20)
AS
	SELECT TOP (1) p.Id, c.Code, c.Libelle, p.Poids, p.DateMesure
	FROM Pesee p
	JOIN Capteur c ON p.CapteurId = c.Id
	WHERE c.Code = @CodeCapteur
	AND p.DateMesure = (
		SELECT MAX(DateMesure)
		FROM Pesee p2
		JOIN Capteur c2 ON p2.CapteurId = c2.Id
		WHERE c2.Code = @CodeCapteur
	)
	ORDER BY p.DateMesure DESC, p.Id DESC
RETURN 0
