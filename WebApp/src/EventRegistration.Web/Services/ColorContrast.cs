using System.Globalization;

namespace EventRegistration.Web.Services;

/// <summary>Picks dark or white text for a background color, using WCAG relative luminance.</summary>
public static class ColorContrast
{
    public const string DarkText = "#111111";
    public const string LightText = "#FFFFFF";

    /// <summary>Returns the text color with the higher contrast ratio against <paramref name="background"/>.</summary>
    public static string TextFor(string background)
    {
        if (!TryParse(background, out var r, out var g, out var b))
        {
            return DarkText;
        }

        var luminance = Luminance(r, g, b);
        var contrastWithWhite = 1.05 / (luminance + 0.05);
        var contrastWithDark = (luminance + 0.05) / (Luminance(0x11, 0x11, 0x11) + 0.05);
        return contrastWithWhite >= contrastWithDark ? LightText : DarkText;
    }

    /// <summary>Returns the color as #RRGGBB, or the fallback if it is not a valid hex color.</summary>
    public static string Sanitize(string? color, string fallback) =>
        color is not null && TryParse(color, out _, out _, out _) ? color.Trim().ToUpperInvariant() : fallback;

    private static bool TryParse(string color, out int r, out int g, out int b)
    {
        r = g = b = 0;
        var hex = color.Trim();
        if (hex.Length != 7 || hex[0] != '#' || !int.TryParse(hex.AsSpan(1), NumberStyles.HexNumber, CultureInfo.InvariantCulture, out var value))
        {
            return false;
        }

        r = (value >> 16) & 0xFF;
        g = (value >> 8) & 0xFF;
        b = value & 0xFF;
        return true;
    }

    private static double Luminance(int r, int g, int b) =>
        0.2126 * Channel(r) + 0.7152 * Channel(g) + 0.0722 * Channel(b);

    private static double Channel(int value)
    {
        var c = value / 255.0;
        return c <= 0.03928 ? c / 12.92 : Math.Pow((c + 0.055) / 1.055, 2.4);
    }
}
