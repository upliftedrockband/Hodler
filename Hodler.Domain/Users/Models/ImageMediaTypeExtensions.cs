using System.Net.Mime;

namespace Hodler.Domain.Users.Models;

public static class ImageMediaTypeExtensions
{
    public static string ToImageMediaType(this string extension) => extension.ToLowerInvariant() switch
    {
        ".jpg" or ".jpeg" => MediaTypeNames.Image.Jpeg,
        ".png" => MediaTypeNames.Image.Png,
        ".gif" => MediaTypeNames.Image.Gif,
        ".webp" => "image/webp",
        _ => MediaTypeNames.Application.Octet
    };
}
