using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MemoirApi.Data;
using MemoirApi.DTOs;
using MemoirApi.Models;

namespace MemoirApi.Controllers;

[Authorize]
[ApiController]
[Route("api/[controller]")]
public class MemoriesController : ControllerBase
{
    private readonly MemoirDbContext _db;
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    public MemoriesController(MemoirDbContext db) => _db = db;

    [HttpGet]
    public async Task<ActionResult<List<MemoryResponse>>> GetAll([FromQuery] MemoryType? type)
    {
        var query = _db.Memories.Where(m => m.UserId == UserId);

        if (type.HasValue)
            query = query.Where(m => m.Type == type.Value);

        var memories = await query
            .OrderByDescending(m => m.Date)
            .Select(m => new MemoryResponse(m.Id, m.Type, m.Title, m.Content, m.Mood, m.Date, m.CreatedAt))
            .ToListAsync();

        return Ok(memories);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<MemoryResponse>> GetById(Guid id)
    {
        var m = await _db.Memories.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (m == null) return NotFound();

        return Ok(new MemoryResponse(m.Id, m.Type, m.Title, m.Content, m.Mood, m.Date, m.CreatedAt));
    }

    [HttpPost]
    public async Task<ActionResult<MemoryResponse>> Create(MemoryRequest request)
    {
        var memory = new Memory
        {
            UserId = UserId,
            Type = request.Type,
            Title = request.Title,
            Content = request.Content,
            Mood = request.Mood,
            Date = request.Date.Kind == DateTimeKind.Unspecified ? DateTime.SpecifyKind(request.Date, DateTimeKind.Utc) : request.Date.ToUniversalTime()
        };

        _db.Memories.Add(memory);
        await _db.SaveChangesAsync();

        var response = new MemoryResponse(memory.Id, memory.Type, memory.Title, memory.Content, memory.Mood, memory.Date, memory.CreatedAt);
        return CreatedAtAction(nameof(GetById), new { id = memory.Id }, response);
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<MemoryResponse>> Update(Guid id, MemoryRequest request)
    {
        var memory = await _db.Memories.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (memory == null) return NotFound();

        memory.Type = request.Type;
        memory.Title = request.Title;
        memory.Content = request.Content;
        memory.Mood = request.Mood;
        memory.Date = request.Date.Kind == DateTimeKind.Unspecified ? DateTime.SpecifyKind(request.Date, DateTimeKind.Utc) : request.Date.ToUniversalTime();

        await _db.SaveChangesAsync();

        return Ok(new MemoryResponse(memory.Id, memory.Type, memory.Title, memory.Content, memory.Mood, memory.Date, memory.CreatedAt));
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var memory = await _db.Memories.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (memory == null) return NotFound();

        _db.Memories.Remove(memory);
        await _db.SaveChangesAsync();

        return NoContent();
    }
}
