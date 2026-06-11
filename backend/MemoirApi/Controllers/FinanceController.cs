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
public class FinanceController : ControllerBase
{
    private readonly MemoirDbContext _db;
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    public FinanceController(MemoirDbContext db) => _db = db;

    [HttpGet]
    public async Task<ActionResult<List<FinanceResponse>>> GetAll([FromQuery] FinanceType? type)
    {
        var query = _db.FinanceRecords.Where(f => f.UserId == UserId);

        if (type.HasValue)
            query = query.Where(f => f.Type == type.Value);

        var records = await query
            .OrderByDescending(f => f.Date)
            .Select(f => new FinanceResponse(f.Id, f.Type, f.Amount, f.Currency, f.PersonName, f.Note, f.Date, f.CreatedAt))
            .ToListAsync();

        return Ok(records);
    }

    [HttpGet("summary")]
    public async Task<ActionResult<FinanceSummary>> GetSummary()
    {
        var records = await _db.FinanceRecords.Where(f => f.UserId == UserId).ToListAsync();

        var summary = new FinanceSummary(
            TotalIncome: records.Where(r => r.Type == FinanceType.Income || r.Type == FinanceType.BankDeposit).Sum(r => r.Amount),
            TotalExpense: records.Where(r => r.Type == FinanceType.Expense || r.Type == FinanceType.ShoppingBill || r.Type == FinanceType.BankWithdrawal).Sum(r => r.Amount),
            TotalLent: records.Where(r => r.Type == FinanceType.MoneyLent).Sum(r => r.Amount),
            TotalBorrowed: records.Where(r => r.Type == FinanceType.MoneyBorrowed).Sum(r => r.Amount),
            RecordCount: records.Count
        );

        return Ok(summary);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<FinanceResponse>> GetById(Guid id)
    {
        var f = await _db.FinanceRecords.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (f == null) return NotFound();

        return Ok(new FinanceResponse(f.Id, f.Type, f.Amount, f.Currency, f.PersonName, f.Note, f.Date, f.CreatedAt));
    }

    [HttpPost]
    public async Task<ActionResult<FinanceResponse>> Create(FinanceRequest request)
    {
        var record = new FinanceRecord
        {
            UserId = UserId,
            Type = request.Type,
            Amount = request.Amount,
            Currency = request.Currency,
            PersonName = request.PersonName,
            Note = request.Note,
            Date = request.Date.Kind == DateTimeKind.Unspecified ? DateTime.SpecifyKind(request.Date, DateTimeKind.Utc) : request.Date.ToUniversalTime()
        };

        _db.FinanceRecords.Add(record);
        await _db.SaveChangesAsync();

        var response = new FinanceResponse(record.Id, record.Type, record.Amount, record.Currency, record.PersonName, record.Note, record.Date, record.CreatedAt);
        return CreatedAtAction(nameof(GetById), new { id = record.Id }, response);
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<FinanceResponse>> Update(Guid id, FinanceRequest request)
    {
        var record = await _db.FinanceRecords.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (record == null) return NotFound();

        record.Type = request.Type;
        record.Amount = request.Amount;
        record.Currency = request.Currency;
        record.PersonName = request.PersonName;
        record.Note = request.Note;
        record.Date = request.Date.Kind == DateTimeKind.Unspecified ? DateTime.SpecifyKind(request.Date, DateTimeKind.Utc) : request.Date.ToUniversalTime();

        await _db.SaveChangesAsync();

        return Ok(new FinanceResponse(record.Id, record.Type, record.Amount, record.Currency, record.PersonName, record.Note, record.Date, record.CreatedAt));
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var record = await _db.FinanceRecords.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (record == null) return NotFound();

        _db.FinanceRecords.Remove(record);
        await _db.SaveChangesAsync();

        return NoContent();
    }
}
