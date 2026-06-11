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
public class HealthController : ControllerBase
{
    private readonly MemoirDbContext _db;
    private Guid UserId => Guid.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    public HealthController(MemoirDbContext db) => _db = db;

    // ── Medicines ──

    [HttpGet("medicines")]
    public async Task<ActionResult<List<MedicineResponse>>> GetMedicines([FromQuery] bool? activeOnly)
    {
        var query = _db.Medicines.Where(m => m.UserId == UserId);

        if (activeOnly == true)
            query = query.Where(m => m.IsActive);

        var medicines = await query
            .OrderBy(m => m.Time)
            .Select(m => new MedicineResponse(m.Id, m.Name, m.Dosage, m.Time, m.Notes, m.IsActive, m.CreatedAt))
            .ToListAsync();

        return Ok(medicines);
    }

    [HttpPost("medicines")]
    public async Task<ActionResult<MedicineResponse>> CreateMedicine(MedicineRequest request)
    {
        var medicine = new Medicine
        {
            UserId = UserId,
            Name = request.Name,
            Dosage = request.Dosage,
            Time = request.Time,
            Notes = request.Notes,
            IsActive = request.IsActive
        };

        _db.Medicines.Add(medicine);
        await _db.SaveChangesAsync();

        return Created("", new MedicineResponse(medicine.Id, medicine.Name, medicine.Dosage, medicine.Time, medicine.Notes, medicine.IsActive, medicine.CreatedAt));
    }

    [HttpPut("medicines/{id}")]
    public async Task<ActionResult<MedicineResponse>> UpdateMedicine(Guid id, MedicineRequest request)
    {
        var medicine = await _db.Medicines.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (medicine == null) return NotFound();

        medicine.Name = request.Name;
        medicine.Dosage = request.Dosage;
        medicine.Time = request.Time;
        medicine.Notes = request.Notes;
        medicine.IsActive = request.IsActive;

        await _db.SaveChangesAsync();

        return Ok(new MedicineResponse(medicine.Id, medicine.Name, medicine.Dosage, medicine.Time, medicine.Notes, medicine.IsActive, medicine.CreatedAt));
    }

    [HttpDelete("medicines/{id}")]
    public async Task<IActionResult> DeleteMedicine(Guid id)
    {
        var medicine = await _db.Medicines.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (medicine == null) return NotFound();

        _db.Medicines.Remove(medicine);
        await _db.SaveChangesAsync();

        return NoContent();
    }

    // ── Emergency Contacts ──

    [HttpGet("contacts")]
    public async Task<ActionResult<List<EmergencyContactResponse>>> GetContacts()
    {
        var contacts = await _db.EmergencyContacts
            .Where(c => c.UserId == UserId)
            .OrderBy(c => c.Name)
            .Select(c => new EmergencyContactResponse(c.Id, c.Name, c.Relation, c.Phone, c.Notes, c.CreatedAt))
            .ToListAsync();

        return Ok(contacts);
    }

    [HttpPost("contacts")]
    public async Task<ActionResult<EmergencyContactResponse>> CreateContact(EmergencyContactRequest request)
    {
        var contact = new EmergencyContact
        {
            UserId = UserId,
            Name = request.Name,
            Relation = request.Relation,
            Phone = request.Phone,
            Notes = request.Notes
        };

        _db.EmergencyContacts.Add(contact);
        await _db.SaveChangesAsync();

        return Created("", new EmergencyContactResponse(contact.Id, contact.Name, contact.Relation, contact.Phone, contact.Notes, contact.CreatedAt));
    }

    [HttpPut("contacts/{id}")]
    public async Task<ActionResult<EmergencyContactResponse>> UpdateContact(Guid id, EmergencyContactRequest request)
    {
        var contact = await _db.EmergencyContacts.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (contact == null) return NotFound();

        contact.Name = request.Name;
        contact.Relation = request.Relation;
        contact.Phone = request.Phone;
        contact.Notes = request.Notes;

        await _db.SaveChangesAsync();

        return Ok(new EmergencyContactResponse(contact.Id, contact.Name, contact.Relation, contact.Phone, contact.Notes, contact.CreatedAt));
    }

    [HttpDelete("contacts/{id}")]
    public async Task<IActionResult> DeleteContact(Guid id)
    {
        var contact = await _db.EmergencyContacts.FirstOrDefaultAsync(x => x.Id == id && x.UserId == UserId);
        if (contact == null) return NotFound();

        _db.EmergencyContacts.Remove(contact);
        await _db.SaveChangesAsync();

        return NoContent();
    }
}
