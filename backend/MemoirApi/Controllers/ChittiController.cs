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
[Route("api/chitti")]
public class ChittiController : ControllerBase
{
    private readonly MemoirDbContext _db;
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    public ChittiController(MemoirDbContext db) => _db = db;

    // ── Groups ───────────────────────────────────────────────────────────────

    [HttpGet]
    public async Task<ActionResult<List<ChittiGroupSummary>>> GetAll()
    {
        var groups = await _db.ChittiGroups
            .Where(g => g.UserId == UserId)
            .Include(g => g.Members)
            .Include(g => g.Payments)
            .OrderByDescending(g => g.StartDate)
            .ToListAsync();

        return Ok(groups.Select(ToSummary).ToList());
    }

    [HttpGet("overview")]
    public async Task<ActionResult<ChittiSummaryResponse>> GetOverview()
    {
        var groups = await _db.ChittiGroups
            .Where(g => g.UserId == UserId)
            .Include(g => g.Payments)
            .ToListAsync();

        return Ok(new ChittiSummaryResponse(
            TotalGroups: groups.Count,
            TotalMonthlyCommitment: groups.Sum(g => g.MonthlyAmount),
            TotalPaidAllGroups: groups.Sum(g => g.Payments.Sum(p => p.AmountPaid))
        ));
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<ChittiGroupDetail>> GetById(Guid id)
    {
        var group = await _db.ChittiGroups
            .Include(g => g.Members)
            .Include(g => g.Payments)
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        return Ok(ToDetail(group));
    }

    [HttpPost]
    public async Task<ActionResult<ChittiGroupSummary>> Create(ChittiGroupRequest req)
    {
        var group = new ChittiGroup
        {
            UserId = UserId,
            Name = req.Name,
            TotalMembers = req.TotalMembers,
            MonthlyAmount = req.MonthlyAmount,
            StartDate = req.StartDate.Kind == DateTimeKind.Unspecified ? DateTime.SpecifyKind(req.StartDate, DateTimeKind.Utc) : req.StartDate.ToUniversalTime(),
            EndDate = req.EndDate.Kind == DateTimeKind.Unspecified ? DateTime.SpecifyKind(req.EndDate, DateTimeKind.Utc) : req.EndDate.ToUniversalTime(),
            MyRole = req.MyRole
        };

        _db.ChittiGroups.Add(group);
        await _db.SaveChangesAsync();

        return CreatedAtAction(nameof(GetById), new { id = group.Id }, ToSummary(group));
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<ChittiGroupSummary>> Update(Guid id, ChittiGroupRequest req)
    {
        var group = await _db.ChittiGroups
            .Include(g => g.Members)
            .Include(g => g.Payments)
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        group.Name = req.Name;
        group.TotalMembers = req.TotalMembers;
        group.MonthlyAmount = req.MonthlyAmount;
        group.StartDate = req.StartDate.Kind == DateTimeKind.Unspecified ? DateTime.SpecifyKind(req.StartDate, DateTimeKind.Utc) : req.StartDate.ToUniversalTime();
        group.EndDate = req.EndDate.Kind == DateTimeKind.Unspecified ? DateTime.SpecifyKind(req.EndDate, DateTimeKind.Utc) : req.EndDate.ToUniversalTime();
        group.MyRole = req.MyRole;

        await _db.SaveChangesAsync();
        return Ok(ToSummary(group));
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(Guid id)
    {
        var group = await _db.ChittiGroups
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        _db.ChittiGroups.Remove(group);
        await _db.SaveChangesAsync();
        return NoContent();
    }

    // ── Members ──────────────────────────────────────────────────────────────

    [HttpGet("{id}/members")]
    public async Task<ActionResult<List<ChittiMemberResponse>>> GetMembers(Guid id)
    {
        var group = await _db.ChittiGroups
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        var members = await _db.ChittiMembers
            .Where(m => m.GroupId == id)
            .OrderBy(m => m.Name)
            .Select(m => new ChittiMemberResponse(m.Id, m.Name, m.Phone, m.AuctionMonth, m.CreatedAt))
            .ToListAsync();

        return Ok(members);
    }

    [HttpPost("{id}/members")]
    public async Task<ActionResult<ChittiMemberResponse>> AddMember(Guid id, ChittiMemberRequest req)
    {
        var group = await _db.ChittiGroups
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        var member = new ChittiMember
        {
            GroupId = id,
            Name = req.Name,
            Phone = req.Phone,
            AuctionMonth = req.AuctionMonth
        };

        _db.ChittiMembers.Add(member);
        await _db.SaveChangesAsync();

        return CreatedAtAction(nameof(GetMembers), new { id },
            new ChittiMemberResponse(member.Id, member.Name, member.Phone, member.AuctionMonth, member.CreatedAt));
    }

    [HttpDelete("{id}/members/{memberId}")]
    public async Task<IActionResult> DeleteMember(Guid id, Guid memberId)
    {
        var group = await _db.ChittiGroups
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        var member = await _db.ChittiMembers
            .FirstOrDefaultAsync(m => m.Id == memberId && m.GroupId == id);

        if (member == null) return NotFound();

        _db.ChittiMembers.Remove(member);
        await _db.SaveChangesAsync();
        return NoContent();
    }

    // ── Payments ─────────────────────────────────────────────────────────────

    [HttpGet("{id}/payments")]
    public async Task<ActionResult<List<ChittiPaymentResponse>>> GetPayments(Guid id)
    {
        var group = await _db.ChittiGroups
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        var payments = await _db.ChittiPayments
            .Where(p => p.GroupId == id)
            .OrderByDescending(p => p.PaidOn)
            .Select(p => new ChittiPaymentResponse(
                p.Id, p.MemberId, p.MemberName, p.Month, p.AmountPaid, p.PaidOn, p.Notes, p.CreatedAt))
            .ToListAsync();

        return Ok(payments);
    }

    [HttpPost("{id}/payments")]
    public async Task<ActionResult<ChittiPaymentResponse>> AddPayment(Guid id, ChittiPaymentRequest req)
    {
        var group = await _db.ChittiGroups
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        var payment = new ChittiPayment
        {
            GroupId = id,
            MemberId = req.MemberId,
            MemberName = req.MemberName,
            Month = req.Month,
            AmountPaid = req.AmountPaid,
            PaidOn = req.PaidOn,
            Notes = req.Notes
        };

        _db.ChittiPayments.Add(payment);
        await _db.SaveChangesAsync();

        return CreatedAtAction(nameof(GetPayments), new { id },
            new ChittiPaymentResponse(
                payment.Id, payment.MemberId, payment.MemberName,
                payment.Month, payment.AmountPaid, payment.PaidOn,
                payment.Notes, payment.CreatedAt));
    }

    [HttpDelete("{id}/payments/{paymentId}")]
    public async Task<IActionResult> DeletePayment(Guid id, Guid paymentId)
    {
        var group = await _db.ChittiGroups
            .FirstOrDefaultAsync(g => g.Id == id && g.UserId == UserId);

        if (group == null) return NotFound();

        var payment = await _db.ChittiPayments
            .FirstOrDefaultAsync(p => p.Id == paymentId && p.GroupId == id);

        if (payment == null) return NotFound();

        _db.ChittiPayments.Remove(payment);
        await _db.SaveChangesAsync();
        return NoContent();
    }

    // ── Helpers ──────────────────────────────────────────────────────────────

    private static ChittiGroupSummary ToSummary(ChittiGroup g)
    {
        var totalMonths = (int)Math.Ceiling((g.EndDate - g.StartDate).TotalDays / 30.0);
        var elapsed = (int)Math.Ceiling((DateTime.UtcNow - g.StartDate).TotalDays / 30.0);
        var remaining = Math.Max(0, totalMonths - elapsed);
        var paid = g.Payments?.Sum(p => p.AmountPaid) ?? 0;

        return new ChittiGroupSummary(
            g.Id, g.Name, g.TotalMembers, g.MonthlyAmount,
            g.StartDate, g.EndDate, g.MyRole,
            remaining, paid, g.Members?.Count ?? 0, g.CreatedAt);
    }

    private static ChittiGroupDetail ToDetail(ChittiGroup g)
    {
        var totalMonths = (int)Math.Ceiling((g.EndDate - g.StartDate).TotalDays / 30.0);
        var elapsed = (int)Math.Ceiling((DateTime.UtcNow - g.StartDate).TotalDays / 30.0);
        var remaining = Math.Max(0, totalMonths - elapsed);
        var paid = g.Payments?.Sum(p => p.AmountPaid) ?? 0;

        var members = g.Members?
            .Select(m => new ChittiMemberResponse(m.Id, m.Name, m.Phone, m.AuctionMonth, m.CreatedAt))
            .ToList() ?? new();

        var payments = g.Payments?
            .OrderByDescending(p => p.PaidOn)
            .Select(p => new ChittiPaymentResponse(
                p.Id, p.MemberId, p.MemberName, p.Month, p.AmountPaid, p.PaidOn, p.Notes, p.CreatedAt))
            .ToList() ?? new();

        return new ChittiGroupDetail(
            g.Id, g.Name, g.TotalMembers, g.MonthlyAmount,
            g.StartDate, g.EndDate, g.MyRole,
            remaining, paid, members, payments, g.CreatedAt);
    }
}
