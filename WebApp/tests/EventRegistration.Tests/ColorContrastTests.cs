using EventRegistration.Web.Services;

namespace EventRegistration.Tests;

public class ColorContrastTests
{
    [Theory]
    [InlineData("#12303B", ColorContrast.LightText)] // Day of Data primary: dark teal
    [InlineData("#F2B544", ColorContrast.DarkText)]  // Day of Data button: yellow
    [InlineData("#FFFFFF", ColorContrast.DarkText)]
    [InlineData("#000000", ColorContrast.LightText)]
    public void Picks_the_readable_text_color(string background, string expected) =>
        Assert.Equal(expected, ColorContrast.TextFor(background));

    [Theory]
    [InlineData("red")]
    [InlineData("#12303")]
    [InlineData("12303B0")]
    [InlineData("#GGGGGG")]
    [InlineData("#123456;}body{display:none")]
    public void Rejects_anything_but_a_hex_color(string color) =>
        Assert.Equal("#000000", ColorContrast.Sanitize(color, "#000000"));

    [Fact]
    public void Keeps_a_valid_color() =>
        Assert.Equal("#ED4D31", ColorContrast.Sanitize(" #ed4d31 ", "#000000"));
}
