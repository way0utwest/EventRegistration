using EventRegistration.Web.Data;
using EventRegistration.Web.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddRazorPages();
builder.Services.AddMemoryCache();

builder.Services.Configure<BrandOptions>(builder.Configuration.GetSection(BrandOptions.SectionName));
builder.Services
    .AddOptions<DataApiOptions>()
    .Bind(builder.Configuration.GetSection(DataApiOptions.SectionName))
    .Validate(o => Uri.TryCreate(o.BaseUrl, UriKind.Absolute, out _) && o.BaseUrl.EndsWith('/'),
        "DataApi:BaseUrl must be an absolute URL ending in a slash, such as http://localhost:5000/api/.")
    .ValidateOnStart();

// The app reaches SQL Server only through Data API builder. It holds no database login.
builder.Services.AddHttpClient<DataApiClient>((services, client) =>
{
    var options = services.GetRequiredService<Microsoft.Extensions.Options.IOptions<DataApiOptions>>().Value;
    client.BaseAddress = new Uri(options.BaseUrl);
    client.Timeout = TimeSpan.FromSeconds(10);
});
builder.Services.AddHttpClient(nameof(DataApiHealthCheck), client => client.Timeout = TimeSpan.FromSeconds(5));
builder.Services.AddScoped<IEventRepository, EventRepository>();
builder.Services.AddScoped<BrandResolver>();
builder.Services.AddSingleton<SitePages>();
builder.Services.AddSingleton(TimeProvider.System);

builder.Services.AddHealthChecks().AddCheck<DataApiHealthCheck>("data-api");

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Error");
}

// Frames only from Zeffy (registration) and Google Maps (venue maps). The layout uses an inline style block for brand colors.
app.Use(async (context, next) =>
{
    context.Response.Headers.ContentSecurityPolicy =
        "default-src 'self'; img-src 'self' https: data:; style-src 'self' 'unsafe-inline'; script-src 'self'; " +
        "frame-src https://www.zeffy.com https://www.google.com; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'";
    context.Response.Headers.XContentTypeOptions = "nosniff";
    context.Response.Headers["Referrer-Policy"] = "strict-origin-when-cross-origin";
    await next(context);
});

app.UseStatusCodePagesWithReExecute("/Error", "?code={0}");
app.MapStaticAssets();
app.UseMiddleware<BrandMiddleware>();
app.UseRouting();

app.MapHealthChecks("/health");
app.MapRazorPages().WithStaticAssets();

app.Run();

// Lets the page tests start the app with WebApplicationFactory.
public partial class Program;
