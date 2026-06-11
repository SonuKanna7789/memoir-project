using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MemoirApi.Data;
using MemoirApi.DTOs;
using MemoirApi.Models;
using MemoirApi.Services;

namespace MemoirApi.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class VaultController : ControllerBase
{
    private readonly MemoirDbContext _db;
    private readonly IEncryptionService _encryption;
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    public VaultController(MemoirDbContext db, IEncryptionService encryption)
    {
        _db = db;
        _encryption = encryption;
    }

    [HttpGet]
    public async Task<ActionResult<List<VaultResponse>>> GetAll()
    {
        var entries = await _db.VaultEntries
            .Where(v => v.UserId == UserId)
            .OrderBy(v => v.Platform)
            .ToListAsync();

        var response = entries.Select(v => new VaultResponse(
            v.Id, v.Platform, v.Username,
            _encryption.Decrypt(v.EncryptedPassword),
            v.Notes, v.CreatedAt
        )).ToList();

        return Ok(response);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<VaultResponse>> GetById(Guid id)
    {
        var v = await _db.VaultEntries.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (v == null) return NotFound();

        return Ok(new VaultResponse(v.Id, v.Platform, v.Username,
            _encryption.Decrypt(v.EncryptedPassword), v.Notes, v.CreatedAt));
    }

    [HttpPost]
    public async Task<ActionResult<VaultResponse>> Create(VaultRequest request)
    {
        var entry = new VaultEntry
        {
            UserId = UserId,
            Platform = request.Platform,
            Username = request.Username,
            EncryptedPassword = _encryption.Encrypt(request.Password),
            Notes = request.Notes
        };

        _db.VaultEntries.Add(entry);
        await _db.SaveChangesAsync();

        return Created("", new VaultResponse(entry.Id, entry.Platform, entry.Username,
            request.Password, entry.Notes, entry.CreatedAt));
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<VaultResponse>> Update(Guid id, VaultRequest request)
    {
        var entry = await _db.VaultEntries.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (entry == null) return NotFound();

        entry.Platform = request.Platform;
        entry.Username = request.Username;
        entry.EncryptedPassword = _encryption.Encrypt(request.Password);
        entry.Notes = request.Notes;

        await _db.SaveChangesAsync();

        return Ok(new VaultResponse(entry.Id, entry.Platform, entry.Username,
            request.Password, entry.Notes, entry.CreatedAt));
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var entry = await _db.VaultEntries.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (entry == null) return NotFound();

        _db.VaultEntries.Remove(entry);
        await _db.SaveChangesAsync();

        return NoContent();
    }
}
