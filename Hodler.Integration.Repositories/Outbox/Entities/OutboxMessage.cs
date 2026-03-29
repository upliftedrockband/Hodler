namespace Hodler.Integration.Repositories.Outbox.Entities;

public class OutboxMessage : Entity
{
    public Guid Id { get; set; }
    public string EventType { get; set; } = null!;
    public string Payload { get; set; } = null!;
    public DateTimeOffset OccurredOn { get; set; }
    public DateTimeOffset? ProcessedOn { get; set; }
    public int RetryCount { get; set; }
    public string? Error { get; set; }
}