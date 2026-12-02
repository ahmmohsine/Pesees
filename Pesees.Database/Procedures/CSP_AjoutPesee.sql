CREATE PROCEDURE [AcquisitionSchema].[CSP_AjoutPesee]
	@CodeCapteur NVARCHAR(20),
	@Poids decimal(10,3),
	@DateMesure datetime2(0)
AS
DECLARE @CapteurId INT;

IF @Poids is null OR @Poids < 0
BEGIN
	RAISERROR('Le poids spécifié est invalide.', 16, 1);
	RETURN;
END	
if(@DateMesure is null OR @DateMesure > SYSDATETIME())
BEGIN
	RAISERROR('La date de mesure spécifiée est invalide.', 16, 1);
	RETURN;
END
SET @CapteurId = (SELECT Id FROM Capteur WHERE Code = @CodeCapteur AND Actif = 1)
IF @CodeCapteur is null OR @CapteurId is NULL
BEGIN
	RAISERROR('Le capteur spécifié n''existe pas ou n''est pas actif.', 16, 1);
	RETURN;
END
Insert into Pesee (CapteurId, Poids, DateMesure)
Values (@CapteurId, @Poids, @DateMesure)
SELECT SCOPE_IDENTITY() as Id