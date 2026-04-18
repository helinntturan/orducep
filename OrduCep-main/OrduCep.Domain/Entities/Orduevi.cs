namespace OrduCep.Domain.Entities;

public class Orduevi
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string Address { get; set; } = string.Empty;
    public string ContactNumber { get; set; } = string.Empty;
    
    // Puanlama ve Konum Bilgileri
    public double AverageRating { get; set; } = 4.5;
    public int ReviewCount { get; set; } = 0;
    public double Latitude { get; set; }
    public double Longitude { get; set; }

    // Yöneticisi olan kullanıcının ID'si
    public string AdminUserId { get; set; } = string.Empty;

    // Navigation Properties
    public ICollection<Review> Reviews { get; set; } = new List<Review>();
    public ICollection<Facility> Facilities { get; set; } = new List<Facility>();
}
