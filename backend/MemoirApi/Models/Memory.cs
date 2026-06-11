namespace MemoirApi.Models;

public enum MemoryType
{
    PersonalMemory,
    BestMoment,
    VoiceNote,
    ImportantEvent,
    Gratitude
}

public enum Mood
{
    Happy,
    Sad,
    Excited,
    Peaceful,
    Grateful,
    Nostalgic
}

public class Memory : BaseEntity
{
    public Guid UserId { get; set; }
    public MemoryType Type { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Content { get; set; } = string.Empty;
    public Mood Mood { get; set; }
    public DateTime Date { get; set; }

    public User User { get; set; } = null!;
}
