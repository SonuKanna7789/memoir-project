namespace MemoirApi.Models;

public class VaultEntry : BaseEntity
{
    public Guid UserId { get; set; }
    public string Platform { get; set; } = string.Empty;
    public string Username { get; set; } = string.Empty;
    public string EncryptedPassword { get; set; } = string.Empty;
    public string? Notes { get; set; }

    public User User { get; set; } = null!;
}
