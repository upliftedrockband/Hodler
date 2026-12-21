using System.Security.Cryptography;

namespace Hodler.ApiService.Deployment;

/// <summary>
/// Creates random secrets once and keeps them in a directory the operator mounts as a
/// persistent volume. Only used when <c>HODLER_SECRETS_DIR</c> is set and no secret was
/// supplied, for installers (CasaOS) that cannot generate one themselves.
/// </summary>
/// <remarks>
/// The secrets are random, never derived from the database connection, so knowing the
/// connection string does not reveal them. Anyone who can read the volume can read them,
/// which is the same trust boundary as the database volume next to it.
/// </remarks>
internal static class PersistedSecrets
{
    internal const string JwtSecretFileName = "jwt-secret-key";
    internal const string ApiKeyEncryptionFileName = "api-key-encryption-key";

    private const int SecretBytes = 48;
    private const int MinimumSecretLength = 32;

    /// <summary>
    /// Returns the secret stored in <paramref name="directory"/>/<paramref name="fileName"/>,
    /// creating it first if it does not exist. Throws when the directory is not writable,
    /// because silently using a per-start secret would sign every user out on each restart
    /// and make stored exchange credentials unreadable.
    /// </summary>
    internal static string LoadOrCreate(string directory, string fileName)
    {
        var path = Path.Combine(directory, fileName);

        try
        {
            Directory.CreateDirectory(directory);

            if (File.Exists(path))
                return ReadExisting(path);

            var secret = Convert.ToBase64String(RandomNumberGenerator.GetBytes(SecretBytes));

            try
            {
                using var stream = new FileStream(path, CreateOptions());
                using var writer = new StreamWriter(stream);
                writer.Write(secret);
            }
            catch (IOException) when (File.Exists(path))
            {
                // Another process created it between the existence check and CreateNew.
                return ReadExisting(path);
            }

            return secret;
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        {
            throw new InvalidOperationException(
                $"HODLER_SECRETS_DIR is set to '{directory}', but Hodler cannot store '{fileName}' there. "
                + "Mount a persistent volume that the container user can write, or set JWT_SECRET_KEY and "
                + "API_KEY_ENCRYPTION_KEY explicitly.",
                exception
            );
        }
    }

    private static string ReadExisting(string path)
    {
        var secret = File.ReadAllText(path).Trim();

        if (secret.Length < MinimumSecretLength)
            throw new InvalidOperationException(
                $"The stored secret '{path}' is shorter than {MinimumSecretLength} characters. "
                + "Restore it from a backup or remove it only if no exchange credentials are stored yet."
            );

        return secret;
    }

    private static FileStreamOptions CreateOptions()
    {
        var options = new FileStreamOptions
        {
            Mode = FileMode.CreateNew,
            Access = FileAccess.Write,
            Share = FileShare.None
        };

        if (!OperatingSystem.IsWindows())
            options.UnixCreateMode = UnixFileMode.UserRead | UnixFileMode.UserWrite;

        return options;
    }
}
