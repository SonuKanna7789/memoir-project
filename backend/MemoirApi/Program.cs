using System.Net;
using System.Net.Sockets;
using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using Npgsql;
using MemoirApi.Data;
using MemoirApi.Services;

var builder = WebApplication.CreateBuilder(args);

// ── Database (Supabase PostgreSQL) ──
// Render free tier has no IPv6 outbound. Resolve the Supabase hostname to its
// IPv4 address at startup so Npgsql never attempts an IPv6 connection.
var connectionString = builder.Configuration.GetConnectionString("Supabase")!;
var csb = new NpgsqlConnectionStringBuilder(connectionString);
try
{
    var addresses = await Dns.GetHostAddressesAsync(csb.Host!);
    var ipv4 = addresses.FirstOrDefault(a => a.AddressFamily == AddressFamily.InterNetwork);
    if (ipv4 != null) csb.Host = ipv4.ToString();
}
catch
{
    // DNS resolution failed — fall through and let Npgsql try with the hostname as-is
}
builder.Services.AddDbContext<MemoirDbContext>(options =>
    options.UseNpgsql(csb.ConnectionString));

// ── Services ──
builder.Services.AddScoped<IAuthService, AuthService>();
builder.Services.AddSingleton<IEncryptionService, EncryptionService>();

// ── JWT Authentication ──
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidAudience = builder.Configuration["Jwt:Audience"],
            IssuerSigningKey = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]!))
        };
    });

// ── Controllers ──
builder.Services.AddControllers().AddJsonOptions(options =>
{
    options.JsonSerializerOptions.Converters.Add(new System.Text.Json.Serialization.JsonStringEnumConverter());
});

// ── CORS ──
builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        policy.AllowAnyOrigin().AllowAnyMethod().AllowAnyHeader();
    });
});

// ── Swagger ──
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo { Title = "Memoir API", Version = "v1" });
    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Description = "JWT Authorization header. Enter: Bearer {token}",
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.ApiKey,
        Scheme = "Bearer"
    });
    c.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" }
            },
            Array.Empty<string>()
        }
    });
});

var app = builder.Build();

// ── Verify database connection on startup ──
// Schema is created manually via schema.sql in Supabase SQL Editor.
// We just confirm connectivity here — no migration needed.
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<MemoirDbContext>();
    try
    {
        await db.Database.CanConnectAsync();
        Console.WriteLine("✓ Database connection successful.");
    }
    catch (Exception ex)
    {
        Console.WriteLine($"✗ Database connection failed: {ex.Message}");
        // Don't crash on startup — let the health endpoint report the issue
    }
}

// ── Middleware pipeline ──
app.UseSwagger();
app.UseSwaggerUI();

app.UseCors();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.MapGet("/", () => Results.Ok(new { status = "Memoir API is running", version = "1.0" }));

app.Run();
