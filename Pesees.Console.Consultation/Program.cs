using System.Globalization;
using System.Net;
using System.Net.Http.Json;

const string ApiBaseAddress = "https://localhost:7275/";
CultureInfo.CurrentCulture = CultureInfo.GetCultureInfo("fr-BE");

using HttpClient client = new()
{
    BaseAddress = new Uri(ApiBaseAddress),
    Timeout = TimeSpan.FromSeconds(10)
};

while (true)
{
    Console.WriteLine();
    Console.WriteLine("=== Consultation des pesées ===");
    Console.WriteLine("1. Lister les capteurs actifs");
    Console.WriteLine("2. Lister tous les capteurs");
    Console.WriteLine("3. Afficher les pesées d'un capteur sur une période");
    Console.WriteLine("4. Afficher la dernière pesée d'un capteur");
    Console.WriteLine("5. Afficher les statistiques d'un capteur");
    Console.WriteLine("0. Quitter");
    Console.Write("Votre choix : ");

    string? choice = Console.ReadLine();
    if (choice == "0")
        break;

    try
    {
        switch (choice)
        {
            case "1": await ShowSensorsAsync(all: false); break;
            case "2": await ShowSensorsAsync(all: true); break;
            case "3": await ShowWeighingsAsync(); break;
            case "4": await ShowLatestWeighingAsync(); break;
            case "5": await ShowStatisticsAsync(); break;
            default: Console.WriteLine("Choix invalide."); break;
        }
    }
    catch (HttpRequestException exception) when (exception.StatusCode is null)
    {
        Console.WriteLine("L'API de consultation est injoignable. Vérifiez qu'elle est démarrée.");
    }
    catch (HttpRequestException exception)
    {
        Console.WriteLine($"L'API a renvoyé une erreur (code {(int)exception.StatusCode!}).");
    }
    catch (TaskCanceledException)
    {
        Console.WriteLine("L'API ne répond pas (délai dépassé).");
    }
}

async Task ShowSensorsAsync(bool all)
{
    List<Sensor> sensors = await client.GetFromJsonAsync<List<Sensor>>($"api/capteurs?all={all}") ?? [];

    if (sensors.Count == 0)
    {
        Console.WriteLine("Aucun capteur.");
        return;
    }

    foreach (Sensor sensor in sensors)
        Console.WriteLine($"{sensor.Code,-8} {sensor.Libelle,-25} {(sensor.Actif ? "actif" : "inactif")}");
}

async Task ShowWeighingsAsync()
{
    string code = ReadRequired("Code du capteur");
    DateTime? from = ReadOptionalDate("Du");
    DateTime? to = ReadOptionalDate("Au");

    List<string> query = [$"capteur={Uri.EscapeDataString(code)}"];
    if (from is not null)
        query.Add($"du={ToApiDate(from.Value.Date)}");
    if (to is not null)
        query.Add($"au={ToApiDate(to.Value.Date.AddDays(1).AddSeconds(-1))}");

    List<Weighing> weighings = await client.GetFromJsonAsync<List<Weighing>>($"api/pesees?{string.Join('&', query)}") ?? [];

    if (weighings.Count == 0)
    {
        Console.WriteLine("Aucune pesée pour ces critères.");
        return;
    }

    foreach (Weighing weighing in weighings)
        Console.WriteLine($"{weighing.DateMesure:dd/MM/yyyy HH:mm:ss}  {weighing.Code,-8} {weighing.Poids,12:N3} kg");
}

async Task ShowLatestWeighingAsync()
{
    string code = ReadRequired("Code du capteur");

    using HttpResponseMessage response = await client.GetAsync($"api/capteurs/{Uri.EscapeDataString(code)}/derniere-pesee");
    if (response.StatusCode == HttpStatusCode.NotFound)
    {
        Console.WriteLine($"Aucune pesée pour le capteur {code}.");
        return;
    }
    response.EnsureSuccessStatusCode();

    Weighing weighing = (await response.Content.ReadFromJsonAsync<Weighing>())!;
    Console.WriteLine($"Dernière pesée de {weighing.Code} ({weighing.Libelle}) : {weighing.Poids:N3} kg le {weighing.DateMesure:dd/MM/yyyy à HH:mm:ss}");
}

async Task ShowStatisticsAsync()
{
    string code = ReadRequired("Code du capteur");
    DateTime? from = ReadOptionalDate("Du");
    DateTime? to = ReadOptionalDate("Au");

    List<string> query = [];
    if (from is not null)
        query.Add($"du={ToApiDate(from.Value.Date)}");
    if (to is not null)
        query.Add($"au={ToApiDate(to.Value.Date.AddDays(1).AddSeconds(-1))}");

    string url = $"api/capteurs/{Uri.EscapeDataString(code)}/statistiques";
    if (query.Count > 0)
        url += "?" + string.Join('&', query);

    SensorStatistics statistics = (await client.GetFromJsonAsync<SensorStatistics>(url))!;

    if (statistics.NbPesees == 0)
    {
        Console.WriteLine($"Aucune pesée pour le capteur {code} sur cette période.");
        return;
    }

    Console.WriteLine($"Nombre de pesées : {statistics.NbPesees}");
    Console.WriteLine($"Poids minimum    : {statistics.PoidsMin:N3} kg");
    Console.WriteLine($"Poids maximum    : {statistics.PoidsMax:N3} kg");
    Console.WriteLine($"Poids moyen      : {statistics.PoidsMoyen:N3} kg");
}

static string ReadRequired(string label)
{
    while (true)
    {
        Console.Write($"{label} : ");
        string? value = Console.ReadLine()?.Trim();
        if (!string.IsNullOrEmpty(value))
            return value;
        Console.WriteLine("Ce champ est obligatoire.");
    }
}

static DateTime? ReadOptionalDate(string label)
{
    while (true)
    {
        Console.Write($"{label} (jj/mm/aaaa, vide = pas de limite) : ");
        string? value = Console.ReadLine()?.Trim();
        if (string.IsNullOrEmpty(value))
            return null;
        if (DateTime.TryParse(value, CultureInfo.CurrentCulture, DateTimeStyles.None, out DateTime date))
            return date;
        Console.WriteLine("Date invalide.");
    }
}

static string ToApiDate(DateTime date) => date.ToString("yyyy-MM-ddTHH:mm:ss", CultureInfo.InvariantCulture);

record Sensor(int Id, string Code, string Libelle, bool Actif);
record Weighing(int Id, string Code, string Libelle, decimal Poids, DateTime DateMesure);
record SensorStatistics(int NbPesees, decimal? PoidsMin, decimal? PoidsMax, decimal? PoidsMoyen);