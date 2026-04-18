import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute } from '@angular/router';
import { DataService } from '../../../services/data.service';
import { ReservationService } from '../../../services/reservation.service';
import { AuthService } from '../../../services/auth.service';

@Component({
  selector: 'app-facility',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './facility.component.html',
})
export class FacilityComponent implements OnInit {
  facility: any = null;
  slots: any[] = [];
  loading = false;
  selectedSlot: any = null;
  isModalOpen = false;
  actionLoading = false;
  ordueviId = '';
  ordueviName = '';

  constructor(
    private route: ActivatedRoute,
    private dataService: DataService,
    public reservationService: ReservationService,
    private authService: AuthService,
    private cdr: ChangeDetectorRef,
  ) {}

  ngOnInit() {
    this.ordueviId = this.route.parent?.snapshot.params['ordueviId'] || '';

    this.route.params.subscribe(async params => {
      const facilityId = params['facilityId'];
      if (facilityId && this.ordueviId) {
        const facilities = await this.dataService.getFacilities(this.ordueviId);
        this.facility = facilities.find((f: any) => f.id === facilityId) || null;
        if (this.facility?.isAppointmentBased) {
          await this.fetchSlots();
        }
        this.cdr.detectChanges();
      }
    });
  }

  async fetchSlots() {
    this.loading = true;
    this.cdr.detectChanges();
    this.slots = await this.reservationService.getSlots(this.facility.id, new Date());
    this.loading = false;
    this.cdr.detectChanges();
  }

  getSlotClass(slot: any): string {
    if (slot.isAvailable) return 'available';
    const userId = this.authService.loggedInUser?.id;
    if (slot.occupiedByUserId === userId) return 'locked';
    return 'booked';
  }

  getSlotStatusText(slot: any): string {
    if (slot.isAvailable) return 'Müsait';
    const userId = this.authService.loggedInUser?.id;
    if (slot.occupiedByUserId === userId) return 'Sizin';
    return 'Dolu';
  }

  getSlotStatusClass(slot: any): string {
    if (slot.isAvailable) return 'text-success';
    const userId = this.authService.loggedInUser?.id;
    if (slot.occupiedByUserId === userId) return 'text-warning';
    return 'text-danger';
  }

  async handleSlotClick(slot: any) {
    if (!slot.isAvailable) return;
    this.actionLoading = true;
    this.cdr.detectChanges();

    const userId = this.authService.loggedInUser?.id || '';
    const success = await this.reservationService.lockSlot(
      this.facility.id, slot.startTime, slot.endTime, userId
    );

    if (success) {
      this.selectedSlot = slot;
      this.isModalOpen = true;
    } else {
      alert('Üzgünüz, bu saat dilimi az önce bir başka kullanıcı tarafından seçildi.');
      await this.fetchSlots(); // Refresh slots
    }
    this.actionLoading = false;
    this.cdr.detectChanges();
  }

  async handleConfirmReservation() {
    if (!this.selectedSlot || !this.facility) return;
    this.actionLoading = true;
    this.cdr.detectChanges();

    const userId = this.authService.loggedInUser?.id || '';
    const success = await this.reservationService.confirmReservation(
      this.facility.id, this.selectedSlot.startTime, userId
    );

    if (success) {
      alert('Randevunuz Başarıyla Oluşturuldu!');
    } else {
      alert('5 dakikalık süreniz dolmuş veya geçersiz işlem. Lütfen tekrar deneyin.');
    }
    this.isModalOpen = false;
    this.actionLoading = false;
    await this.fetchSlots();
  }

  formatTime(iso: string): string {
    return this.reservationService.formatTime(iso);
  }
}
