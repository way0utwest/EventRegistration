using System.Globalization;

namespace EventRegistration.Web.Services;

public static class Money
{
    /// <summary>Formats a price such as $18 or 25.50 PEN. Whole amounts drop the decimals.</summary>
    public static string Format(decimal amount, string? currency)
    {
        var number = amount == decimal.Truncate(amount)
            ? amount.ToString("#,0", CultureInfo.InvariantCulture)
            : amount.ToString("#,0.00", CultureInfo.InvariantCulture);

        return (currency ?? "").Trim().ToUpperInvariant() switch
        {
            "USD" or "CAD" or "AUD" or "NZD" => $"${number}",
            "EUR" => $"€{number}",
            "GBP" => $"£{number}",
            "" => number,
            var code => $"{number} {code}",
        };
    }
}
