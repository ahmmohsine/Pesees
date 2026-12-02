# Gestion de pesées — Société X

Deux API ASP.NET Core (.NET 10), une base SQL Server sécurisée par schémas et rôles, et une application console.

## Architecture
- `Pesees.Database` : projet SSDT (tables, schémas, rôles, procédures, trigger, script post-déploiement)
- `Tools.Database` : méthodes d'extension ADO.NET pour appeler les procédures stockées
- `Pesees.Api.Acquisition` : `POST /api/pesees` (login `AcquisitionApi`, schéma `AcquisitionSchema`)
- `Pesees.Api.Consultation` : capteurs, pesées, dernière pesée, statistiques (login `ConsultationApi`, schéma `ConsultationSchema`)
- `Pesees.Console.Consultation` : menu console, appelle uniquement l'API Consultation
- `TestsSecurite.sql` : preuve de la séparation des droits (résultats en commentaire)

## Prérequis
- .NET 10 SDK, Visual Studio avec SSDT
- SQL Server 2019 ou plus récent, en **mode d'authentification mixte** (SQL Server et Windows)

## 1. Publier la base
1. Clic droit sur `Pesees.Database` > **Publier**.
2. Nom de la base : `Pesees`.
3. Renseigner les variables SQLCMD `AcquisitionPassword` et `ConsultationPassword`.

Le script post-déploiement crée les logins, les utilisateurs, les rôles et les 3 capteurs de test. Il est idempotent.

## 2. Configurer les secrets
```powershell
dotnet user-secrets set "ConnectionStrings:Acquisition" "Server=<serveur>;Database=Pesees;User Id=AcquisitionApi;Password=<mot de passe>;TrustServerCertificate=True" --project Pesees.Api.Acquisition
dotnet user-secrets set "ConnectionStrings:Consultation" "Server=<serveur>;Database=Pesees;User Id=ConsultationApi;Password=<mot de passe>;TrustServerCertificate=True" --project Pesees.Api.Consultation
```

## 3. Lancer les projets
- API Acquisition : `dotnet run --project Pesees.Api.Acquisition --launch-profile https` → Scalar sur `/scalar`
- API Consultation : `dotnet run --project Pesees.Api.Consultation --launch-profile https` → Scalar sur `/scalar`
- Console : `dotnet run --project Pesees.Console.Consultation`

## 4. Preuves de sécurité
Exécuter `TestsSecurite.sql` dans SSMS. Les résultats obtenus sont notés en commentaire sous chaque test.