CREATE TRIGGER [dbo].[TR_Capteur_InsteadOfDelete]
ON [dbo].[Capteur]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    Update c
    set c.Actif = 0
    from dbo.Capteur c
    where c.Id in (Select Id from deleted)
END