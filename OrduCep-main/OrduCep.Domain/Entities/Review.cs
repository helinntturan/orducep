using System;

namespace OrduCep.Domain.Entities;

public class Review
{
    public Guid Id { get; set; }
    
    public Guid OrdueviId { get; set; }
    public Orduevi Orduevi { get; set; } = null!;
    
    public string UserId { get; set; } = string.Empty;
    public string UserName { get; set; } = string.Empty;
    
    public string Comment { get; set; } = string.Empty;
    public double Rating { get; set; } // 1-5
    
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
