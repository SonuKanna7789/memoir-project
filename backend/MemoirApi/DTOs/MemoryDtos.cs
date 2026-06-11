using MemoirApi.Models;

namespace MemoirApi.DTOs;

public record MemoryRequest(
    MemoryType Type,
    string Title,
    string Content,
    Mood Mood,
    DateTime Date
);

public record MemoryResponse(
    Guid Id,
    MemoryType Type,
    string Title,
    string Content,
    Mood Mood,
    DateTime Date,
    DateTime CreatedAt
);
