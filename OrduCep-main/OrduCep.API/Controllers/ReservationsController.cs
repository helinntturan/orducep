using Microsoft.AspNetCore.Mvc;
using OrduCep.Application.Interfaces;
using OrduCep.Application.Services;
using OrduCep.Infrastructure.Persistence;

namespace OrduCep.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ReservationsController : ControllerBase
{
    private readonly IReservationService _reservationService;

    public ReservationsController(IReservationService reservationService)
    {
        _reservationService = reservationService;
    }

    /// <summary>
    /// Bir tesis (Örn: Berber) için o günkü tüm müsait (ve dolu) saatleri getirir.
    /// </summary>
    [HttpGet("slots/{facilityId}/{date}")]
    public async Task<IActionResult> GetAvailableTimeSlots(Guid facilityId, DateTime date)
    {
        try
        {
            var slots = await _reservationService.GetAvailableTimeSlotsAsync(facilityId, date);
            return Ok(slots);
        }
        catch (Exception ex)
        {
            return BadRequest(new { Message = ex.Message });
        }
    }

    /// <summary>
    /// Test için tüm tesisleri getirir.
    /// </summary>
    [HttpGet("facilities")]
    public async Task<IActionResult> GetFacilities([FromServices] IApplicationDbContext context)
    {
        var facilities = await Microsoft.EntityFrameworkCore.EntityFrameworkQueryableExtensions.ToListAsync(
            context.Facilities.Select(f => new { f.Id, f.Name, TemplateId = f.FacilityTemplateId, f.IsAppointmentBased })
        );
        return Ok(facilities);
    }

    /// <summary>
    /// Kullanıcının randevuyu 5 dakika boyunca kilitlemesi (Çifte randevuyu engellemek için tıklandığı an çalışır).
    /// </summary>
    [HttpPost("lock")]
    public async Task<IActionResult> LockTimeSlot([FromBody] LockRequest request)
    {
        var success = await _reservationService.LockTimeSlotAsync(
            request.FacilityId, 
            request.StartTime, 
            request.EndTime,
            request.UserId);

        if (success)
            return Ok(new { Message = "Randevu sizin için 5 dakikalığına geçici olarak kilitlendi." });
        else
            return Conflict(new { Message = "Üzgünüz, bu saat dilimi az önce bir başka kullanıcı tarafından seçildi." });
    }

    /// <summary>
    /// Kilidi alınmış olan randevuyu son olarak onaylamak (Onayla tuşuna basıldığında).
    /// </summary>
    [HttpPost("confirm")]
    public async Task<IActionResult> ConfirmReservation([FromBody] ConfirmRequest request)
    {
        var success = await _reservationService.ConfirmReservationAsync(request.FacilityId, request.StartTime, request.UserId);

        if (success)
            return Ok(new { Message = "Randevunuz başarıyla oluşturuldu." });
        else
            return BadRequest(new { Message = "5 dakikalık süreniz dolmuş veya geçersiz bir işlem. Lütfen baştan alın." });
    }

    /// <summary>
    /// Kullanıcının tüm randevularını getirir.
    /// </summary>
    [HttpGet("my/{userId}")]
    public async Task<IActionResult> GetMyReservations(string userId, [FromServices] IApplicationDbContext context)
    {
        var reservations = await Microsoft.EntityFrameworkCore.EntityFrameworkQueryableExtensions.ToListAsync(
            context.Reservations
                .Where(r => r.UserId == userId && r.Status != "Cancelled" && r.Status != "Locked")
                .Join(context.Facilities,
                    r => r.FacilityId,
                    f => f.Id,
                    (r, f) => new { Reservation = r, Facility = f })
                .Join(context.Orduevleri,
                    rf => rf.Facility.OrdueviId,
                    o => o.Id,
                    (rf, o) => new
                    {
                        rf.Reservation.Id,
                        rf.Reservation.FacilityId,
                        FacilityName = rf.Facility.Name,
                        OrdueviName = o.Name,
                        rf.Reservation.StartTime,
                        rf.Reservation.EndTime,
                        Date = rf.Reservation.StartTime.ToString("dd.MM.yyyy"),
                        rf.Reservation.Status
                    })
        );

        return Ok(reservations);
    }

    /// <summary>
    /// Randevu iptal eder.
    /// </summary>
    [HttpPost("{id}/cancel")]
    public async Task<IActionResult> CancelReservation(Guid id, [FromServices] IApplicationDbContext context)
    {
        var reservation = await context.Reservations.FindAsync(id);
        if (reservation == null)
            return NotFound(new { Message = "Randevu bulunamadı." });

        reservation.Status = "Cancelled";
        await context.SaveChangesAsync(HttpContext.RequestAborted);

        return Ok(new { Message = "Randevunuz başarıyla iptal edildi." });
    }
}

// Request Nesneleri (İç içe kısa yazıyorum test için)
public class LockRequest
{
    public Guid FacilityId { get; set; }
    public DateTime StartTime { get; set; }
    public DateTime EndTime { get; set; }
    public string UserId { get; set; } = string.Empty;
}

public class ConfirmRequest
{
    public Guid FacilityId { get; set; }
    public DateTime StartTime { get; set; }
    public string UserId { get; set; } = string.Empty;
}
