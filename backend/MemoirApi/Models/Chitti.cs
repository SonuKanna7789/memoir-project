namespace MemoirApi.Models;

public class ChittiGroup : BaseEntity
{
    public Guid UserId { get; set; }
    public string Name { get; set; } = string.Empty;
    public int TotalMembers { get; set; }
    public decimal MonthlyAmount { get; set; }
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public string MyRole { get; set; } = "Member"; // "Organizer" or "Member"

    public User User { get; set; } = null!;
    public ICollection<ChittiMember> Members { get; set; } = new List<ChittiMember>();
    public ICollection<ChittiPayment> Payments { get; set; } = new List<ChittiPayment>();
}

public class ChittiMember : BaseEntity
{
    public Guid GroupId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public int? AuctionMonth { get; set; } // month number (1-based) when they received the pot

    public ChittiGroup Group { get; set; } = null!;
}

public class ChittiPayment : BaseEntity
{
    public Guid GroupId { get; set; }
    public Guid? MemberId { get; set; }
    public string MemberName { get; set; } = string.Empty;
    public int Month { get; set; }
    public decimal AmountPaid { get; set; }
    public DateTime PaidOn { get; set; }
    public string? Notes { get; set; }

    public ChittiGroup Group { get; set; } = null!;
}
