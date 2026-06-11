namespace MemoirApi.DTOs;

public record VaultRequest(
    string Platform,
    string Username,
    string Password,
    string? Notes
);

public record VaultResponse(
    Guid Id,
    string Platform,
    string Username,
    string Password,
    string? Notes,
    DateTime CreatedAt
);

public record TimelineItem(
    Guid Id,
    string Category,  // memory, finance, health
    string Type,
    string Title,
    string? Description,
    DateTime Date,
    DateTime CreatedAt
);

public record SearchRequest(
    string? Keyword,
    int? Month,
    int? Year
);

public record DashboardSummary(
    int TotalMemories,
    int TotalFinanceRecords,
    int ActiveMedicines,
    int EmergencyContacts,
    int VaultEntries,
    MemoryResponse? LatestMemory,
    List<MedicineResponse> MedicineAlerts
);
