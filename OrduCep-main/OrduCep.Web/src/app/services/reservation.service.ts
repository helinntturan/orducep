import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { environment } from '../../environments/environment';
import { firstValueFrom } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class ReservationService {

  constructor(private http: HttpClient) {}

  async getSlots(facilityId: string, date: Date): Promise<any[]> {
    try {
      const dateStr = date.toISOString().split('T')[0]; // yyyy-MM-dd
      const res = await firstValueFrom(
        this.http.get<any[]>(`${environment.apiUrl}/Reservations/slots/${facilityId}/${dateStr}`)
      );
      return res || [];
    } catch {
      return [];
    }
  }

  async lockSlot(facilityId: string, startTime: string, endTime: string, userId: string): Promise<boolean> {
    try {
      await firstValueFrom(
        this.http.post(`${environment.apiUrl}/Reservations/lock`, {
          facilityId, startTime, endTime, userId
        })
      );
      return true;
    } catch {
      return false;
    }
  }

  async confirmReservation(facilityId: string, startTime: string, userId: string): Promise<boolean> {
    try {
      await firstValueFrom(
        this.http.post(`${environment.apiUrl}/Reservations/confirm`, {
          facilityId, startTime, userId
        })
      );
      return true;
    } catch {
      return false;
    }
  }

  async getMyReservations(userId: string): Promise<any[]> {
    try {
      const res = await firstValueFrom(
        this.http.get<any[]>(`${environment.apiUrl}/Reservations/my/${userId}`)
      );
      return res || [];
    } catch {
      return [];
    }
  }

  async cancelReservation(reservationId: string): Promise<boolean> {
    try {
      await firstValueFrom(
        this.http.post(`${environment.apiUrl}/Reservations/${reservationId}/cancel`, {})
      );
      return true;
    } catch {
      return false;
    }
  }

  formatTime(iso: string): string {
    return new Date(iso).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  }
}
