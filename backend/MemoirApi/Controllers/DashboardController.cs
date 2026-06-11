using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MemoirApi.Data;
using MemoirApi.DTOs;
using MemoirApi.Services;

namespace MemoirApi.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class DashboardController : ControllerBase
{
    private readonly MemoirDbContext _db;
    private readonly IEncryptionService _encryption;
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    public DashboardController(MemoirDbContext db, IEncryptionService encryption)
    {
        _db = db;
        _encryption = encryption;
    }

    [HttpGet("summary")]
    public async Task<ActionResult<DashboardSummary>> GetSummary()
    {
        var memoriesCount = await _db.Memories.CountAsync(m => m.UserId == UserId);
        var financeCount = await _db.FinanceRecords.CountAsync(f => f.UserId == UserId);
        var activeMeds = await _db.Medicines.CountAsync(m => m.UserId == UserId && m.IsActive);
        var contactsCount = await _db.EmergencyContacts.CountAsync(c => c.UserId == UserId);
        var vaultCount = await _db.VaultEntries.CountAsync(v => v.UserId == UserId);

        var latestMemory = await _db.Memories
            .Where(m => m.UserId == UserId)
            .OrderByDescending(m => m.Date)
            .Select(m => new MemoryResponse(m.Id, m.Type, m.Title, m.Content, m.Mood, m.Date, m.CreatedAt))
            .FirstOrDefaultAsync();

        var medicineAlerts = await _db.Medicines
            .Where(m => m.UserId == UserId && m.IsActive)
            .OrderBy(m => m.Time)
            .Select(m => new MedicineResponse(m.Id, m.Name, m.Dosage, m.Time, m.Notes, m.IsActive, m.CreatedAt))
            .ToListAsync();

        return Ok(new DashboardSummary(
            memoriesCount, financeCount, activeMeds,
            contactsCount, vaultCount, latestMemory, medicineAlerts
        ));
    }

    [HttpGet("timeline")]
    public async Task<ActionResult<List<TimelineItem>>> GetTimeline()
    {
        var items = new List<TimelineItem>();

        var memories = await _db.Memories
            .Where(m => m.UserId == UserId)
            .Select(m => new TimelineItem(m.Id, "memory", m.Type.ToString(), m.Title, m.Content, m.Date, m.CreatedAt))
            .ToListAsync();
        items.AddRange(memories);

        var finances = await _db.FinanceRecords
            .Where(f => f.UserId == UserId)
            .Select(f => new TimelineItem(f.Id, "finance", f.Type.ToString(), $"{f.Type}: ₹{f.Amount}", f.Note, f.Date, f.CreatedAt))
            .ToListAsync();
        items.AddRange(finances);

        var medicines = await _db.Medicines
            .Where(m => m.UserId == UserId)
            .Select(m => new TimelineItem(m.Id, "health", "Medicine", m.Name, $"{m.Dosage} at {m.Time}", m.CreatedAt, m.CreatedAt))
            .ToListAsync();
        items.AddRange(medicines);

        return Ok(items.OrderByDescending(i => i.Date).ToList());
    }

    [HttpGet("search")]
    public async Task<ActionResult<List<TimelineItem>>> Search([FromQuery] string? keyword, [FromQuery] int? month, [FromQuery] int? year)
    {
        var items = new List<TimelineItem>();

        // Search memories
        var memQuery = _db.Memories.Where(m => m.UserId == UserId);
        if (!string.IsNullOrEmpty(keyword))
            memQuery = memQuery.Where(m => m.Title.ToLower().Contains(keyword.ToLower()) || m.Content.ToLower().Contains(keyword.ToLower()));
        if (month.HasValue)
            memQuery = memQuery.Where(m => m.Date.Month == month.Value);
        if (year.HasValue)
            memQuery = memQuery.Where(m => m.Date.Year == year.Value);

        items.AddRange(await memQuery
            .Select(m => new TimelineItem(m.Id, "memory", m.Type.ToString(), m.Title, m.Content, m.Date, m.CreatedAt))
            .ToListAsync());

        // Search finance
        var finQuery = _db.FinanceRecords.Where(f => f.UserId == UserId);
        if (!string.IsNullOrEmpty(keyword))
            finQuery = finQuery.Where(f => (f.Note != null && f.Note.ToLower().Contains(keyword.ToLower())) || (f.PersonName != null && f.PersonName.ToLower().Contains(keyword.ToLower())));
        if (month.HasValue)
            finQuery = finQuery.Where(f => f.Date.Month == month.Value);
        if (year.HasValue)
            finQuery = finQuery.Where(f => f.Date.Year == year.Value);

        items.AddRange(await finQuery
            .Select(f => new TimelineItem(f.Id, "finance", f.Type.ToString(), $"{f.Type}: ₹{f.Amount}", f.Note, f.Date, f.CreatedAt))
            .ToListAsync());

        // Search contacts
        if (!string.IsNullOrEmpty(keyword))
        {
            var contacts = await _db.EmergencyContacts
                .Where(c => c.UserId == UserId && (c.Name.ToLower().Contains(keyword.ToLower()) || c.Relation.ToLower().Contains(keyword.ToLower())))
                .Select(c => new TimelineItem(c.Id, "health", "Contact", c.Name, $"{c.Relation} — {c.Phone}", c.CreatedAt, c.CreatedAt))
                .ToListAsync();
            items.AddRange(contacts);
        }

        // Search vault
        if (!string.IsNullOrEmpty(keyword))
        {
            var vault = await _db.VaultEntries
                .Where(v => v.UserId == UserId && (v.Platform.ToLower().Contains(keyword.ToLower()) || v.Username.ToLower().Contains(keyword.ToLower())))
                .Select(v => new TimelineItem(v.Id, "vault", "Password", v.Platform, v.Username, v.CreatedAt, v.CreatedAt))
                .ToListAsync();
            items.AddRange(vault);
        }

        return Ok(items.OrderByDescending(i => i.Date).ToList());
    }
}
