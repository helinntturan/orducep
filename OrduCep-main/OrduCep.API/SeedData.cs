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

        // ────────────────────────────────────────────────────────────────
        // 1. Tesis Şablonları — Sadece hiç şablon yoksa ekle
        // ────────────────────────────────────────────────────────────────
        FacilityTemplate berberTemplate, koforTemplate, lokantaTemplate,
                          pideTemplate, pastaneTemplate, cayBahcesiTemplate;

        if (!await context.FacilityTemplates.AnyAsync())
        {
            berberTemplate     = new FacilityTemplate { Id = Guid.NewGuid(), Name = "Berber",      Icon = "scissors",    HasBookingSystem = true  };
            koforTemplate      = new FacilityTemplate { Id = Guid.NewGuid(), Name = "Kuaför",      Icon = "brush",       HasBookingSystem = true  };
            lokantaTemplate    = new FacilityTemplate { Id = Guid.NewGuid(), Name = "Lokanta",     Icon = "restaurant",  HasBookingSystem = false };
            pideTemplate       = new FacilityTemplate { Id = Guid.NewGuid(), Name = "Pide Salonu", Icon = "pizza-slice", HasBookingSystem = false };
            pastaneTemplate    = new FacilityTemplate { Id = Guid.NewGuid(), Name = "Pastane",     Icon = "cookie",      HasBookingSystem = false };
            cayBahcesiTemplate = new FacilityTemplate { Id = Guid.NewGuid(), Name = "Çay Bahçesi", Icon = "coffee",      HasBookingSystem = false };

            context.FacilityTemplates.AddRange(
                berberTemplate, koforTemplate, lokantaTemplate,
                pideTemplate, pastaneTemplate, cayBahcesiTemplate);
            await context.SaveChangesAsync();
        }
        else
        {
            berberTemplate     = await context.FacilityTemplates.FirstAsync(t => t.Name == "Berber");
            koforTemplate      = await context.FacilityTemplates.FirstAsync(t => t.Name == "Kuaför");
            lokantaTemplate    = await context.FacilityTemplates.FirstAsync(t => t.Name == "Lokanta");
            pideTemplate       = await context.FacilityTemplates.FirstAsync(t => t.Name == "Pide Salonu");
            pastaneTemplate    = await context.FacilityTemplates.FirstAsync(t => t.Name == "Pastane");
            cayBahcesiTemplate = await context.FacilityTemplates.FirstAsync(t => t.Name == "Çay Bahçesi");
        }

        // ────────────────────────────────────────────────────────────────
        // 2. Her orduevine tesis ekle (varsa atla, mevcut veriye dokunma)
        // ────────────────────────────────────────────────────────────────
        var tumOrduevleri = await context.Orduevleri.ToListAsync();

        foreach (var orduevi in tumOrduevleri)
        {
            // Bu orduevine zaten tesis eklenmişse geç
            bool hasFacilities = await context.Facilities.AnyAsync(f => f.OrdueviId == orduevi.Id);
            if (hasFacilities) continue;

            // LOKANTA
            var lokanta = new Facility
            {
                Id = Guid.NewGuid(),
                OrdueviId = orduevi.Id,
                FacilityTemplateId = lokantaTemplate.Id,
                Name = $"{orduevi.Name} Ana Lokanta",
                Description = "Geleneksel Türk mutfağından zengin seçenekler.",
                OpeningTime = new TimeSpan(7, 0, 0),
                ClosingTime = new TimeSpan(21, 0, 0),
                WeeklyMenuJson = "{\"Pazartesi\":[\"Ezogelin Çorbası\",\"Pirinç Pilavı\",\"Kuru Fasulye\",\"Ayran\"],"
                               + "\"Salı\":[\"Mercimek Çorbası\",\"Bulgur Pilavı\",\"Tavuk Sote\",\"Cacık\"],"
                               + "\"Çarşamba\":[\"Domates Çorbası\",\"Makarna\",\"Köfte\",\"Ayran\"],"
                               + "\"Perşembe\":[\"Yayla Çorbası\",\"Şehriye Pilavı\",\"Etli Nohut\",\"Yoğurt\"],"
                               + "\"Cuma\":[\"İşkembe Çorbası\",\"Pilav\",\"Balık\",\"Cacık\"],"
                               + "\"Cumartesi\":[\"Tarhana Çorbası\",\"Makarna\",\"Izgara Köfte\",\"Ayran\"],"
                               + "\"Pazar\":[\"Kemik Suyu\",\"Pirinç Pilavı\",\"Kuzu Tandır\",\"Hoşaf\"]}",
                IsActive = true
            };
            context.Facilities.Add(lokanta);

            // BERBER
            var berber = new Facility
            {
                Id = Guid.NewGuid(),
                OrdueviId = orduevi.Id,
                FacilityTemplateId = berberTemplate.Id,
                Name = "Erkek Kuaförü (Berber)",
                Description = "Profesyonel saç ve sakal bakımı.",
                OpeningTime = new TimeSpan(8, 0, 0),
                ClosingTime = new TimeSpan(18, 0, 0),
                SlotDurationInMinutes = 20,
                IsAppointmentBased = true,
                IsActive = true
            };
            context.Facilities.Add(berber);

            // KUAFÖR
            var kofor = new Facility
            {
                Id = Guid.NewGuid(),
                OrdueviId = orduevi.Id,
                FacilityTemplateId = koforTemplate.Id,
                Name = "Bayan Kuaförü",
                Description = "Saç kesimi, fön, boya ve bakım hizmetleri.",
                OpeningTime = new TimeSpan(9, 0, 0),
                ClosingTime = new TimeSpan(19, 0, 0),
                SlotDurationInMinutes = 45,
                IsAppointmentBased = true,
                IsActive = true
            };
            context.Facilities.Add(kofor);

            // PİDE SALONU
            var pide = new Facility
            {
                Id = Guid.NewGuid(),
                OrdueviId = orduevi.Id,
                FacilityTemplateId = pideTemplate.Id,
                Name = "Teras Pide & Lahmacun",
                Description = "Taş fırında pide ve lahmacun.",
                OpeningTime = new TimeSpan(11, 0, 0),
                ClosingTime = new TimeSpan(22, 0, 0),
                IsActive = true
            };
            context.Facilities.Add(pide);

            // PASTANE
            var pastane = new Facility
            {
                Id = Guid.NewGuid(),
                OrdueviId = orduevi.Id,
                FacilityTemplateId = pastaneTemplate.Id,
                Name = "Şafak Pastanesi",
                Description = "Taze pasta, börek ve tatlılar.",
                OpeningTime = new TimeSpan(8, 0, 0),
                ClosingTime = new TimeSpan(23, 0, 0),
                IsActive = true
            };
            context.Facilities.Add(pastane);

            // ÇAY BAHÇESİ
            var cayBahcesi = new Facility
            {
                Id = Guid.NewGuid(),
                OrdueviId = orduevi.Id,
                FacilityTemplateId = cayBahcesiTemplate.Id,
                Name = "Dostlar Çay Bahçesi",
                Description = "Açık hava dinlenme ve çay servisi.",
                OpeningTime = new TimeSpan(7, 0, 0),
                ClosingTime = new TimeSpan(23, 30, 0),
                IsActive = true
            };
            context.Facilities.Add(cayBahcesi);

            await context.SaveChangesAsync();

            // Hizmetler
            context.FacilityServices.AddRange(
                // Lokanta
                new FacilityService { Id = Guid.NewGuid(), FacilityId = lokanta.Id,    ServiceName = "Tabldot Yemek", Price = 45.00m,  Category = "ANA YEMEK", IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = lokanta.Id,    ServiceName = "Çorba",         Price = 15.00m,  Category = "ÇORBA",     IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = lokanta.Id,    ServiceName = "Ayran",         Price = 8.00m,   Category = "İÇECEK",    IsActive = true },
                // Berber
                new FacilityService { Id = Guid.NewGuid(), FacilityId = berber.Id,     ServiceName = "Saç Kesimi",    Price = 30.00m,  EstimatedDurationInMinutes = 20, IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = berber.Id,     ServiceName = "Sakal Tıraşı",  Price = 25.00m,  EstimatedDurationInMinutes = 15, IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = berber.Id,     ServiceName = "Saç + Sakal",   Price = 50.00m,  EstimatedDurationInMinutes = 35, IsActive = true },
                // Kuaför
                new FacilityService { Id = Guid.NewGuid(), FacilityId = kofor.Id,      ServiceName = "Fön",           Price = 100.00m, EstimatedDurationInMinutes = 30, IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = kofor.Id,      ServiceName = "Saç Kesimi",    Price = 150.00m, EstimatedDurationInMinutes = 45, IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = kofor.Id,      ServiceName = "Saç Boyama",    Price = 300.00m, EstimatedDurationInMinutes = 90, IsActive = true },
                // Pide
                new FacilityService { Id = Guid.NewGuid(), FacilityId = pide.Id,       ServiceName = "Kıymalı Pide",  Price = 55.00m,  Category = "PİDELER",   IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = pide.Id,       ServiceName = "Peynirli Pide", Price = 50.00m,  Category = "PİDELER",   IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = pide.Id,       ServiceName = "Lahmacun",      Price = 35.00m,  Category = "LAHMACUN",  IsActive = true },
                // Pastane
                new FacilityService { Id = Guid.NewGuid(), FacilityId = pastane.Id,    ServiceName = "Simit",         Price = 10.00m,  Category = "FIRINDA",   IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = pastane.Id,    ServiceName = "Börek",         Price = 25.00m,  Category = "FIRINDA",   IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = pastane.Id,    ServiceName = "Ekler (adet)",  Price = 35.00m,  Category = "TATLI",     IsActive = true },
                // Çay Bahçesi
                new FacilityService { Id = Guid.NewGuid(), FacilityId = cayBahcesi.Id, ServiceName = "Bardak Çay",    Price = 5.00m,   Category = "İÇECEK",    IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = cayBahcesi.Id, ServiceName = "Türk Kahvesi",  Price = 20.00m,  Category = "İÇECEK",    IsActive = true },
                new FacilityService { Id = Guid.NewGuid(), FacilityId = cayBahcesi.Id, ServiceName = "Nescafé",       Price = 25.00m,  Category = "İÇECEK",    IsActive = true }
            );

            await context.SaveChangesAsync();
        }
    }
}
