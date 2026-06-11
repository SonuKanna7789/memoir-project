namespace MemoirApi.Models;

public enum FinanceType
{
    ShoppingBill,
    BankDeposit,
    BankWithdrawal,
    MoneyLent,
    MoneyBorrowed,
    Expense,
    Income
}

public class FinanceRecord : BaseEntity
{
    public Guid UserId { get; set; }
    public FinanceType Type { get; set; }
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "INR";
    public string? PersonName { get; set; }
    public string? Note { get; set; }
    public DateTime Date { get; set; }

    public User User { get; set; } = null!;
}
