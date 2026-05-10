namespace Hodler.Domain.Users.Models;

public sealed class AvatarImage : IDisposable
{
    private static readonly string[] AllowedExtensions = [".jpg", ".jpeg", ".png", ".gif", ".webp"];
    private const int MaxSizeMegabytes = 5;
    private const long MaxSizeBytes = MaxSizeMegabytes * 1024 * 1024;
    private const int MagicBytesHeaderLength = 12;

    public string FileName { get; }
    public string Extension { get; }
    public MemoryStream Content { get; }

    public AvatarImage(Stream stream, string fileName)
    {
        ArgumentNullException.ThrowIfNull(stream);
        ArgumentException.ThrowIfNullOrWhiteSpace(fileName);

        FileName = fileName;

        var extension = Path.GetExtension(fileName)?.ToLowerInvariant();
        if (string.IsNullOrEmpty(extension) || !AllowedExtensions.Contains(extension))
            throw new ArgumentException($"Invalid image type. Allowed types: {string.Join(", ", AllowedExtensions)}.", nameof(fileName));

        Extension = extension;

        Content = new MemoryStream();
        stream.CopyTo(Content);
        Content.Position = 0;

        if (Content.Length == 0)
            throw new ArgumentException("File is empty.", nameof(stream));

        if (Content.Length > MaxSizeBytes)
            throw new ArgumentException($"File is too large. Maximum size is {MaxSizeMegabytes} MB.", nameof(stream));

        if (!HasValidMagicBytes())
            throw new ArgumentException("Invalid image content. The file does not match its declared type.", nameof(stream));

        Content.Position = 0;
    }

    private bool HasValidMagicBytes()
    {
        var header = new byte[MagicBytesHeaderLength];
        var bytesRead = Content.Read(header, 0, MagicBytesHeaderLength);

        return Extension switch
        {
            ".jpg" or ".jpeg" => bytesRead >= 3 && header[0] == 0xFF && header[1] == 0xD8 && header[2] == 0xFF,
            ".png" => bytesRead >= 8
                && header[0] == 0x89 && header[1] == 0x50 && header[2] == 0x4E && header[3] == 0x47
                && header[4] == 0x0D && header[5] == 0x0A && header[6] == 0x1A && header[7] == 0x0A,
            ".gif" => bytesRead >= 6
                && header[0] == 0x47 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x38
                && (header[4] == 0x37 || header[4] == 0x39) && header[5] == 0x61,
            ".webp" => bytesRead >= 12
                && header[0] == 0x52 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x46
                && header[8] == 0x57 && header[9] == 0x45 && header[10] == 0x42 && header[11] == 0x50,
            _ => false
        };
    }

    public void Dispose()
    {
        Content.Dispose();
        GC.SuppressFinalize(this);
    }
}
