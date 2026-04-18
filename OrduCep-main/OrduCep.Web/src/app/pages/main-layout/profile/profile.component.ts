import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { AuthService } from '../../../services/auth.service';
import { ReservationService } from '../../../services/reservation.service';

@Component({
  selector: 'app-profile',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './profile.component.html'
})
export class ProfileComponent implements OnInit {
  reservations: any[] = [];
  loading = true;

  constructor(
    public authService: AuthService,
    private reservationService: ReservationService
  ) {}

  get user() { return this.authService.loggedInUser; }

  get maskedIdentity(): string {
    const id = this.user?.identityNumber;
    if (!id) return '***';
    return id.slice(0, 3) + '****' + id.slice(-2);
  }

  get userInitials(): string {
    return (this.user?.firstName?.[0] || 'K') + (this.user?.lastName?.[0] || 'U');
  }

  get relationBadge(): string {
    if (this.user?.relation === 'Kendisi' || !this.user?.relation) return '⭐ Hak Sahibi';
    return `👥 ${this.user.relation}`;
  }

  async ngOnInit() {
    await this.loadReservations();
  }

  async loadReservations() {
    this.loading = true;
    const userId = this.user?.id || '';
    if (userId) {
      this.reservations = await this.reservationService.getMyReservations(userId);
    }
    this.loading = false;
  }

  formatTime(iso: string): string {
    return this.reservationService.formatTime(iso);
  }

  async cancelReservation(resId: string) {
    if (confirm('Bu randevuyu iptal etmek istediğinize emin misiniz?')) {
      const success = await this.reservationService.cancelReservation(resId);
      if (success) {
        alert('Randevunuz başarıyla iptal edildi.');
        await this.loadReservations();
      } else {
        alert('İptal işlemi başarısız oldu.');
      }
    }
  }
}
