namespace MemoirApi.DTOs;

// ── Requests ────────────────────────────────────────────────────────────────

public record ChittiGroupRequest(
    string Name,
    int TotalMembers,
    decimal MonthlyAmount,
    DateTime StartDate,
    DateTime EndDate,
    string MyRole
);

public record ChittiMemberRequest(
    string Name,
    string Phone,
    int? AuctionMonth
);

public record ChittiPaymentRequest(
    Guid? MemberId,
    string MemberName,
    int Month,
    decimal AmountPaid,
    DateTime PaidOn,
    string? Notes
);

// ── Responses ───────────────────────────────────────────────────────────────

public record ChittiGroupSummary(
    Guid Id,
    string Name,
    int TotalMembers,
    decimal MonthlyAmount,
    DateTime StartDate,
    DateTime EndDate,
    string MyRole,
    int MonthsRemaining,
    decimal TotalPaidSoFar,
    int MemberCount,
    DateTime CreatedAt
);

public record ChittiGroupDetail(
    Guid Id,
    string Name,
    int TotalMembers,
    decimal MonthlyAmount,
    DateTime StartDate,
    DateTime EndDate,
    string MyRole,
    int MonthsRemaining,
    decimal TotalPaidSoFar,
    List<ChittiMemberResponse> Members,
    List<ChittiPaymentResponse> Payments,
    DateTime CreatedAt
);

public record ChittiMemberResponse(
    Guid Id,
    string Name,
    string Phone,
    int? AuctionMonth,
    DateTime CreatedAt
);

public record ChittiPaymentResponse(
    Guid Id,
    Guid? MemberId,
    string MemberName,
    int Month,
    decimal AmountPaid,
    DateTime PaidOn,
    string? Notes,
    DateTime CreatedAt
);

public record ChittiSummaryResponse(
    int TotalGroups,
    decimal TotalMonthlyCommitment,
    decimal TotalPaidAllGroups
);
