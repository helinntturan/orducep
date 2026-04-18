using Microsoft.EntityFrameworkCore;
using OrduCep.Infrastructure.Persistence;
using OrduCep.Application.Interfaces;
using OrduCep.Application.Services;

namespace Microsoft.Extensions.DependencyInjection;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services)
    {
        // Gerçek bir senaryoda burası SQL Server veya PostgreSQL olur ("Server=...;")
        // Biz şu an şemayı hızlı test etmek için In-Memory veritabanı (-gecici bellek-) kullanacağız
        services.AddDbContext<OrduCepDbContext>(options =>
            options.UseInMemoryDatabase("OrduCepTestDb"));
            
        // IApplicationDbContext istendiğinde OrduCepDbContext ver
        services.AddScoped<IApplicationDbContext>(provider => provider.GetRequiredService<OrduCepDbContext>());

        // Application Services
        services.AddScoped<IReservationService, ReservationService>();

        return services;
    }
}
