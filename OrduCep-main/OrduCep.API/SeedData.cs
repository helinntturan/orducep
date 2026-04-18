using Microsoft.EntityFrameworkCore;
using OrduCep.Infrastructure.Persistence;
using OrduCep.Domain.Entities;

namespace OrduCep.API;

public static class SeedData
{
    public static async Task InitializeAsync(IServiceProvider serviceProvider)
    {
        using var scope = serviceProvider.CreateScope();
        var context = scope.ServiceProvider.GetRequiredService<OrduCepDbContext>();

        // Eğer data varsa ekleme yapma
        if (await context.Orduevleri.AnyAsync())
            return;

        // 1. Orduevi Ekleme (Varied Data)
        var ankaraOrduevi = new Orduevi
        {
            Id = Guid.NewGuid(),
            Name = "Ankara Başkent Merkez Orduevi",
            Description = "Ankara merkezde en lüks ve donanımlı tesis.",
            Address = "Kızılay, Ankara",
            ContactNumber = "0312 111 22 33",
            AverageRating = 4.9,
            ReviewCount = 1540,
            Latitude = 39.9208,
            Longitude = 32.8541,
            AdminUserId = "admin-123"
        };
        
        var istanbulOrduevi = new Orduevi
        {
            Id = Guid.NewGuid(),
            Name = "Fenerbahçe Orduevi",
            Description = "Deniz manzaralı, eşsiz bir tesis.",
            Address = "Kadıköy, İstanbul",
            ContactNumber = "0216 123 44 55",
            AverageRating = 4.7,
            ReviewCount = 890,
            Latitude = 40.9700,
            Longitude = 29.0400,
            AdminUserId = "admin-456"
        };

        var izmirOrduevi = new Orduevi
        {
            Id = Guid.NewGuid(),
            Name = "Konak Orduevi",
            Description = "Ege'nin kalbinde tarihi bir doku.",
            Address = "Konak, İzmir",
            ContactNumber = "0232 555 66 77",
            AverageRating = 4.5,
            ReviewCount = 420,
            Latitude = 38.4127,
            Longitude = 27.1384,
            AdminUserId = "admin-789"
        };

        context.Orduevleri.AddRange(ankaraOrduevi, istanbulOrduevi, izmirOrduevi);

        // 2. Tesis Şablonları Ekleme
        var berberTemplate = new FacilityTemplate { Id = Guid.NewGuid(), Name = "Berber", Icon = "scissors", HasBookingSystem = true };
        var pideTemplate = new FacilityTemplate { Id = Guid.NewGuid(), Name = "Pide Salonu", Icon = "pizza-slice", HasBookingSystem = false };
        context.FacilityTemplates.AddRange(berberTemplate, pideTemplate);

        // 3. Ankara Orduevi İçine Yeni Tesisler (Facility) Kurma (Müdürün eklediği an)
        var orduBerberi = new Facility
        {
            Id = Guid.NewGuid(),
            OrdueviId = ankaraOrduevi.Id,
            FacilityTemplateId = berberTemplate.Id,
            Name = "Başçavuşlar Berberi",
            OpeningTime = new TimeSpan(8, 0, 0),   // 08:00
            ClosingTime = new TimeSpan(17, 0, 0),  // 17:00
            SlotDurationInMinutes = 15,            // Saç Kesimi Randevu Aralığı 15 dk
            IsActive = true
        };
        context.Facilities.Add(orduBerberi);

        var subayPidesi = new Facility
        {
            Id = Guid.NewGuid(),
            OrdueviId = ankaraOrduevi.Id,
            FacilityTemplateId = pideTemplate.Id,
            Name = "Açık Teras Pide Salonu",
            IsAppointmentBased = false,            // Randevulu değil!
            OpeningTime = new TimeSpan(11, 0, 0),  // Öğlen başlar
            ClosingTime = new TimeSpan(21, 0, 0),  // Akşam biter
            SlotDurationInMinutes = 0,             // Randevusuz
            IsActive = true
        };
        context.Facilities.Add(subayPidesi);

        // 4. Berber Hizmetlerini Ekleme
        context.FacilityServices.Add(new FacilityService
        {
            Id = Guid.NewGuid(),
            FacilityId = orduBerberi.Id,
            ServiceName = "Saç ve Sakal Kesimi",
            Price = 45.00m,
            EstimatedDurationInMinutes = 30
        });

        // 5. İçeriye öylesine bir tane Onaylanmış randevu ekleyelim (Örn: Sabah 09:00 - 09:15)
        context.Reservations.Add(new Reservation
        {
            Id = Guid.NewGuid(),
            FacilityId = orduBerberi.Id,
            UserId = "asker-ali",
            StartTime = DateTime.UtcNow.Date.AddHours(9), // Bugün Saat 09:00
            EndTime = DateTime.UtcNow.Date.AddHours(9).AddMinutes(15), // Bugün 09:15 Bitiş
            Status = "Approved",
            Note = "Düğün tıraşı."
        });

        await context.SaveChangesAsync();
    }
}
