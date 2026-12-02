using Microsoft.Data.SqlClient;
using Scalar.AspNetCore;
using System.Data.Common;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddOpenApi();

string connectionString = builder.Configuration.GetConnectionString("Consultation")
    ?? throw new InvalidOperationException("Connection string 'Consultation' is missing.");

builder.Services.AddScoped<DbConnection>(_ => new SqlConnection(connectionString));

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
    app.MapScalarApiReference();
}

app.UseHttpsRedirection();
app.MapControllers();

app.Run();