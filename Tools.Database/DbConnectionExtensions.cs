using System.Data;
using System.Data.Common;

namespace Tools.Database;

public static class DbConnectionExtensions
{
    // Une seule valeur (ex. l'Id renvoyé par CSP_AjoutPesee)
    public static T? ExecuteScalar<T>(this DbConnection connection, string procedureName, object? parameters = null)
    {
        using DbCommand command = CreateCommand(connection, procedureName, parameters);
        EnsureOpen(connection);

        object? result = command.ExecuteScalar();
        if (result is null || result is DBNull)
            return default;

        return (T)Convert.ChangeType(result, typeof(T));
    }

    // Une liste de lignes (ex. les capteurs, les pesées)
    public static List<T> ExecuteReader<T>(this DbConnection connection, string procedureName,
        Func<IDataRecord, T> map, object? parameters = null)
    {
        using DbCommand command = CreateCommand(connection, procedureName, parameters);
        EnsureOpen(connection);

        using DbDataReader reader = command.ExecuteReader();
        List<T> items = [];
        while (reader.Read())
            items.Add(map(reader));

        return items;
    }

    private static DbCommand CreateCommand(DbConnection connection, string procedureName, object? parameters)
    {
        DbCommand command = connection.CreateCommand();
        command.CommandText = procedureName;
        command.CommandType = CommandType.StoredProcedure;

        if (parameters is not null)
        {
            foreach (var property in parameters.GetType().GetProperties())
            {
                DbParameter parameter = command.CreateParameter();
                parameter.ParameterName = "@" + property.Name;
                parameter.Value = property.GetValue(parameters) ?? DBNull.Value;
                command.Parameters.Add(parameter);
            }
        }

        return command;
    }

    private static void EnsureOpen(DbConnection connection)
    {
        if (connection.State != ConnectionState.Open)
            connection.Open();
    }
}