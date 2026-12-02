CREATE TABLE [dbo].[Pesee]
(
	[Id] INT NOT NULL PRIMARY KEY identity,
	CapteurId INT NOT NULL,
	Poids DECIMAL(10,3) NOT NULL,
	DateMesure DATETIME2(0) NOT NULL,
	DateReception DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
	Constraint FK_Pesee_Capteur FOREIGN KEY (CapteurId) REFERENCES Capteur(Id),
	Check (Poids >= 0)

)
