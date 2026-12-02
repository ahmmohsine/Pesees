CREATE PROCEDURE [AcquisitionSchema].[CSP_AjoutPesee]
	@CodeCapteur NVARCHAR(20),
	@Poids decimal(10,3),
	@DateMesure datetime2(0),
	@CapteurId int
AS
SET @CapteurId = (SELECT Id FROM Capteur WHERE Code = @CodeCapteur AND Actif = 1)
IF @CapteurId is NULL
BEGIN
	RAISERROR('Le capteur spécifié n''existe pas ou n''est pas actif.', 16, 1);
	RETURN;
END
IF @Poids < 0
BEGIN
	RAISERROR('Le poids spécifié est invalide.', 16, 1);
	RETURN;
END	
Insert into Pesee (CapteurId, Poids, DateMesure)
Values (@CapteurId, @Poids, @DateMesure)
SELECT SCOPE_IDENTITY()