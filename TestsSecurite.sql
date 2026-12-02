USE Pesees;
GO

/* =====================================================================
   TestsSecurite.sql — Preuve de la séparation des droits
   Exécuté en tant que dbo, avec emprunt d'identité (EXECUTE AS USER).
   ===================================================================== */

-- Test 1
-- Résultat obtenu :(1 row affected) Test 1 - AcquisitionApi EXEC CSP_AjoutPesee : OK
BEGIN TRAN; 
EXECUTE AS USER = 'AcquisitionApi';
BEGIN TRY
    EXEC AcquisitionSchema.CSP_AjoutPesee @CodeCapteur = 'BAL-01', @Poids = 100, @DateMesure = '2026-12-01T08:00:00';
    PRINT 'Test 1 - AcquisitionApi EXEC CSP_AjoutPesee : OK';
END TRY
BEGIN CATCH
    PRINT 'Test 1 - AcquisitionApi EXEC CSP_AjoutPesee : REFUSE - ' + ERROR_MESSAGE();
END CATCH
REVERT;
ROLLBACK;
GO

-- Test 2
-- Résultat obtenu : Test 2 - AcquisitionApi EXEC CSP_GetPesees : REFUSE - The EXECUTE permission was denied on the object 'CSP_GetPesees', database 'Pesees', schema 'ConsultationSchema'.
EXECUTE AS USER = 'AcquisitionApi';
BEGIN TRY
    EXEC ConsultationSchema.CSP_GetPesees;
    PRINT 'Test 2 - AcquisitionApi EXEC CSP_GetPesees : OK';
END TRY
BEGIN CATCH
    PRINT 'Test 2 - AcquisitionApi EXEC CSP_GetPesees : REFUSE - ' + ERROR_MESSAGE();
END CATCH
REVERT;
GO

-- Test 3
-- Résultat obtenu :Test 3 - AcquisitionApi EXEC SELECT * FROM dbo.Pesee : REFUSE - The SELECT permission was denied on the object 'Pesee', database 'Pesees', schema 'dbo'.
BEGIN TRAN;  
EXECUTE AS USER = 'AcquisitionApi';
BEGIN TRY
   SELECT * FROM dbo.Pesee
    PRINT 'Test 3 - AcquisitionApi  SELECT * FROM dbo.Pesee : OK';
END TRY
BEGIN CATCH
    PRINT 'Test 3 - AcquisitionApi  SELECT * FROM dbo.Pesee : REFUSE - ' + ERROR_MESSAGE();
END CATCH
REVERT;
ROLLBACK;
GO

-- Test 4 :  
-- Résultat obtenu :Test 4 - ConsultationApi EXEC ConsultationSchema.CSP_GetPesees : OK
BEGIN TRAN;   
EXECUTE AS USER = 'ConsultationApi';
BEGIN TRY
    EXEC ConsultationSchema.CSP_GetPesees
    PRINT 'Test 4 - ConsultationApi EXEC ConsultationSchema.CSP_GetPesees : OK';
END TRY
BEGIN CATCH
    PRINT 'Test 4 - ConsultationApi EXEC ConsultationSchema.CSP_GetPesees: REFUSE - ' + ERROR_MESSAGE();
END CATCH
REVERT;
ROLLBACK;
GO


-- Test 5 : 
-- Résultat obtenu : Test 5 - ConsultationApi EXEC AcquisitionSchema.CSP_AjoutPesee : REFUSE - The EXECUTE permission was denied on the object 'CSP_AjoutPesee', database 'Pesees', schema 'AcquisitionSchema'.
BEGIN TRAN;   
EXECUTE AS USER = 'ConsultationApi';
BEGIN TRY
 EXEC AcquisitionSchema.CSP_AjoutPesee @CodeCapteur = 'BAL-01', @Poids = 100, @DateMesure = '2026-12-01T08:00:00';
    PRINT 'Test 5 - ConsultationApi EXEC  CSP_AjoutPesee: OK';
END TRY
BEGIN CATCH
    PRINT 'Test 5 - ConsultationApi EXEC AcquisitionSchema.CSP_AjoutPesee : REFUSE - ' + ERROR_MESSAGE();
END CATCH
REVERT;
ROLLBACK;
GO


-- Test 6 :
-- Résultat obtenu :Test 6 - ConsultationApi EXEC INSERT INTO dbo.Pesee : REFUSE - The INSERT permission was denied on the object 'Pesee', database 'Pesees', schema 'dbo'.
BEGIN TRAN;   
EXECUTE AS USER = 'ConsultationApi';
BEGIN TRY
INSERT INTO dbo.Pesee (CapteurId, Poids, DateMesure) VALUES (1, 100, '2026-12-01T08:00:00');
PRINT 'Test 6 - ConsultationApi  INSERT INTO dbo.Pesee : OK';
END TRY
BEGIN CATCH
    PRINT 'Test 6 - ConsultationApi  INSERT INTO dbo.Pesee : REFUSE - ' + ERROR_MESSAGE();
END CATCH
REVERT;
ROLLBACK;
GO