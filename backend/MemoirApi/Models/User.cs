namespace MemoirApi.Models;

public class User : BaseEntity
{
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public string? AvatarUrl { get; set; }

    // Navigation properties
    public ICollection<Memory> Memories { get; set; } = new List<Memory>();
    public ICollection<FinanceRecord> FinanceRecords { get; set; } = new List<FinanceRecord>();
    public ICollection<Medicine> Medicines { get; set; } = new List<Medicine>();
    public ICollection<EmergencyContact> EmergencyContacts { get; set; } = new List<EmergencyContact>();
    public ICollection<VaultEntry> VaultEntries { get; set; } = new List<VaultEntry>();
}
