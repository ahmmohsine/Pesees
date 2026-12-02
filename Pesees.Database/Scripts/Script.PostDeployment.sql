/*
Post-Deployment Script Template							
--------------------------------------------------------------------------------------
 Crée les logins, les utilisateurs et les rôles des deux API, puis insère les capteurs de test. Script idempotent.			
--------------------------------------------------------------------------------------
*/
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'AcquisitionApi')
    CREATE LOGIN [AcquisitionApi] WITH PASSWORD = '$(AcquisitionPassword)';

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'AcquisitionApi')
    CREATE USER [AcquisitionApi] FOR LOGIN [AcquisitionApi];

IF ISNULL(IS_ROLEMEMBER('AcquisitionRole', 'AcquisitionApi'),0)=0
    ALTER ROLE [AcquisitionRole] ADD MEMBER [AcquisitionApi];


IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'ConsultationApi')
    CREATE LOGIN [ConsultationApi] WITH PASSWORD = '$(ConsultationPassword)';

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'ConsultationApi')
    CREATE USER [ConsultationApi] FOR LOGIN [ConsultationApi];

IF ISNULL(IS_ROLEMEMBER('ConsultationRole', 'ConsultationApi'),0)=0
    ALTER ROLE [ConsultationRole] ADD MEMBER [ConsultationApi];

IF NOT EXISTS (SELECT 1 FROM dbo.Capteur WHERE Code = 'BAL-01')
    INSERT INTO dbo.Capteur (Code, Libelle) VALUES ('BAL-01', 'Balance quai 1');
    IF NOT EXISTS (SELECT 1 FROM dbo.Capteur WHERE Code = 'BAL-02')
    INSERT INTO dbo.Capteur (Code, Libelle) VALUES ('BAL-02', 'Balance quai 2');

IF NOT EXISTS (SELECT 1 FROM dbo.Capteur WHERE Code = 'BAL-03')
    INSERT INTO dbo.Capteur (Code, Libelle, Actif) VALUES ('BAL-03', 'Balance réserve', 0);