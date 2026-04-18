using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using OrduCep.Application.Interfaces;

namespace OrduCep.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class OrduevleriController : ControllerBase
{
    private readonly IApplicationDbContext _context;

    public OrduevleriController(IApplicationDbContext context)
    {
        _context = context;
    }

    /// <summary>
    /// Tüm orduevlerini listeler.
    /// </summary>
    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var orduevleri = await _context.Orduevleri
            .Select(o => new
            {
                o.Id,
                o.Name,
                o.Description,
                Location = o.Address,
                o.ContactNumber
            })
            .ToListAsync();

        return Ok(orduevleri);
    }

    /// <summary>
    /// Bir orduevine ait tesisleri, hizmetleri ve personel bilgisiyle birlikte getirir.
    /// </summary>
    [HttpGet("{ordueviId}/facilities")]
    public async Task<IActionResult> GetFacilities(Guid ordueviId)
    {
        var facilities = await _context.Facilities
            .Where(f => f.OrdueviId == ordueviId && f.IsActive)
            .Include(f => f.Services)
            .Include(f => f.StaffMembers)
            .Select(f => new
            {
                f.Id,
                f.Name,
                f.IsAppointmentBased,
                Type = f.IsAppointmentBased ? "appointment" : "walk-in",
                Image = "", // Görseller henüz backend'de yok
                Desc = "",
                Services = f.Services.Where(s => s.IsActive).Select(s => new
                {
                    s.ServiceName,
                    Price = s.Price.ToString("0")
                }),
                Staff = f.StaffMembers.Select(sm => sm.UserId),
                Hours = new
                {
                    WeekdayOpen = f.OpeningTime.ToString(@"hh\:mm"),
                    WeekdayClose = f.ClosingTime.ToString(@"hh\:mm")
                }
            })
            .ToListAsync();

        return Ok(facilities);
    }
}
