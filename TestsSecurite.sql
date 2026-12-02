USE Pesees;
GO

/* =====================================================================
   TestsSecurite.sql — Preuve de la séparation des droits
   Exécuté en tant que dbo, avec emprunt d'identité (EXECUTE AS USER).
   ===================================================================== */

-- Test 1 : AcquisitionApi exécute SA procédure → attendu : OK
BEGIN TRAN;   -- la pesée de test sera annulée à la fin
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
-- Résultat obtenu : Test 1 - AcquisitionApi EXEC CSP_AjoutPesee : Ok
GO

-- Test 2 : AcquisitionApi exécute une procédure de Consultation → attendu : Refusé (EXECUTE)
EXECUTE AS USER = 'AcquisitionApi';
BEGIN TRY
    EXEC ConsultationSchema.CSP_GetPesees;
    PRINT 'Test 2 - AcquisitionApi EXEC CSP_GetPesees : OK';
END TRY
BEGIN CATCH
    PRINT 'Test 2 - AcquisitionApi EXEC CSP_GetPesees : REFUSE - ' + ERROR_MESSAGE();
END CATCH
REVERT;
-- Résultat obtenu : Test 2 - AcquisitionApi EXEC CSP_GetPesees : REFUSE - The EXECUTE permission was denied on the object 'CSP_GetPesees', database 'Pesees', schema 'ConsultationSchema'.

GO