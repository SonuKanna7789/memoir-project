namespace MemoirApi.DTOs;

public record MedicineRequest(
    string Name,
    string Dosage,
    string Time,
    string? Notes,
    bool IsActive
);

public record MedicineResponse(
    Guid Id,
    string Name,
    string Dosage,
    string Time,
    string? Notes,
    bool IsActive,
    DateTime CreatedAt
);

public record EmergencyContactRequest(
    string Name,
    string Relation,
    string Phone,
    string? Notes
);

public record EmergencyContactResponse(
    Guid Id,
    string Name,
    string Relation,
    string Phone,
    string? Notes,
    DateTime CreatedAt
);
