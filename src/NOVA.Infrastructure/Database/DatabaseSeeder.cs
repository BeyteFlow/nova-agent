using Microsoft.EntityFrameworkCore;
using Nova.Core.Abstractions;
using Nova.Core.Models;
using Nova.Infrastructure.Providers;

namespace Nova.Infrastructure.Database;

/// <summary>Creates the local database and the default local provider on first run.</summary>
public static class DatabaseSeeder
{
    public static async Task EnsureSeededAsync(
        NovaDbContext db,
        IProviderCatalog providers,
        ISettingsStore settings,
        CancellationToken ct = default)
    {
        await db.Database.EnsureCreatedAsync(ct);
        await PatchSchemaAsync(db, ct);

        var existing = await providers.GetProvidersAsync(ct);
        if (existing.Count > 0) return;

        var ollama = new ProviderRecord
        {
            Name = "Ollama (local)",
            ProviderType = ProviderKind.Ollama,
            BaseUrl = ProviderKind.DefaultBaseUrl(ProviderKind.Ollama),
            Enabled = true,
        };
        await providers.SaveProviderAsync(ollama, ct);

        await providers.SaveModelAsync(new ModelRecord
        {
            ProviderId = ollama.Id,
            ModelName = "qwen3.5:4b",
            DisplayName = "Qwen 3.5 4B (local)",
            IsDefault = true,
            Capabilities = """["tools","streaming"]""",
        }, ct);

        // Default to the local provider; cloud is opt-in per the privacy model.
        var current = settings.Current;
        current.DefaultProviderId = ollama.Id;
        current.DefaultModel = "qwen3.5:4b";
        await settings.SaveAsync(current, ct);
    }

    /// <summary>
    /// EnsureCreated never alters an existing file, and there are no migrations, so
    /// columns added later are patched in here. Runs on every start and is a no-op
    /// once the column exists.
    /// </summary>
    public static async Task PatchSchemaAsync(NovaDbContext db, CancellationToken ct = default)
    {
        (string Column, string Type)[] added = [("Tools", "TEXT"), ("DurationMs", "INTEGER")];

        await db.Database.OpenConnectionAsync(ct);
        try
        {
            var connection = db.Database.GetDbConnection();

            foreach (var (column, type) in added)
            {
                if (await HasColumnAsync(connection, "Messages", column, ct)) continue;

                await using var alter = connection.CreateCommand();
                alter.CommandText = $"ALTER TABLE Messages ADD COLUMN {column} {type} NULL";
                await alter.ExecuteNonQueryAsync(ct);
            }
        }
        finally
        {
            await db.Database.CloseConnectionAsync();
        }
    }

    private static async Task<bool> HasColumnAsync(
        System.Data.Common.DbConnection connection,
        string table,
        string column,
        CancellationToken ct)
    {
        await using var pragma = connection.CreateCommand();
        pragma.CommandText = $"PRAGMA table_info({table})";

        await using var reader = await pragma.ExecuteReaderAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            if (string.Equals(reader.GetString(1), column, StringComparison.OrdinalIgnoreCase))
                return true;
        }

        return false;
    }
}
