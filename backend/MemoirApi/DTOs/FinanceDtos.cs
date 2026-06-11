using MemoirApi.Models;

namespace MemoirApi.DTOs;

public record FinanceRequest(
    FinanceType Type,
    decimal Amount,
    string Currency,
    string? PersonName,
    string? Note,
    DateTime Date
);

public record FinanceResponse(
    Guid Id,
    FinanceType Type,
    decimal Amount,
    string Currency,
    string? PersonName,
    string? Note,
    DateTime Date,
    DateTime CreatedAt
);

public record FinanceSummary(
    decimal TotalIncome,
    decimal TotalExpense,
    decimal TotalLent,
    decimal TotalBorrowed,
    int RecordCount
);
