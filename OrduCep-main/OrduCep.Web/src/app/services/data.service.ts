import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { environment } from '../../environments/environment';
import { firstValueFrom } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class DataService {

  constructor(private http: HttpClient) {}

  async getAllOrduevis(): Promise<any[]> {
    try {
      const res = await firstValueFrom(this.http.get<any[]>(`${environment.apiUrl}/Orduevleri`));
      return res || [];
    } catch {
      return [];
    }
  }

  async getFacilities(ordueviId: string): Promise<any[]> {
    try {
      const res = await firstValueFrom(
        this.http.get<any[]>(`${environment.apiUrl}/Orduevleri/${ordueviId}/facilities`)
      );
      return res || [];
    } catch {
      return [];
    }
  }
}
