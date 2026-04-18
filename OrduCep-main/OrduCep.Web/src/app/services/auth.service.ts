import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { environment } from '../../environments/environment';
import { User, RegisterForm } from '../models/user.model';
import { firstValueFrom } from 'rxjs';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private _isAuthenticated = false;
  private _userRole: 'user' | 'admin' | null = null;
  private _loggedInUser: User | null = null;

  get isAuthenticated(): boolean { return this._isAuthenticated; }
  get userRole(): string | null { return this._userRole; }
  get loggedInUser(): User | null { return this._loggedInUser; }

  constructor(private http: HttpClient) {
    // Sayfa yenilendiğinde localStorage'dan kullanıcı bilgisini geri yükle
    const saved = localStorage.getItem('orducep_user');
    if (saved) {
      try {
        this._loggedInUser = JSON.parse(saved);
        this._isAuthenticated = true;
        this._userRole = localStorage.getItem('orducep_role') as 'user' | 'admin' || 'user';
      } catch { /* ignore */ }
    }
  }

  async login(identityNo: string, password: string, role: 'user' | 'admin'): Promise<boolean> {
    if (role === 'admin') {
      this._userRole = 'admin';
      this._isAuthenticated = true;
      localStorage.setItem('orducep_role', 'admin');
      return true;
    }

    if (!identityNo || !password) {
      alert('Lütfen T.C. kimlik no ve şifre giriniz.');
      return false;
    }

    try {
      const res: any = await firstValueFrom(this.http.post(`${environment.apiUrl}/Auth/login`, {
        identityNumber: identityNo,
        password: password
      }));

      this._loggedInUser = {
        id: res.id,
        firstName: res.firstName,
        lastName: res.lastName,
        identityNumber: res.identityNumber,
        relation: res.relation,
        ownerTcNo: res.ownerTcNo,
        ownerFirstName: res.ownerFirstName,
        ownerLastName: res.ownerLastName,
        ownerRank: res.ownerRank
      };
      this._userRole = 'user';
      this._isAuthenticated = true;

      localStorage.setItem('orducep_user', JSON.stringify(this._loggedInUser));
      localStorage.setItem('orducep_role', 'user');
      return true;
    } catch (err: any) {
      const msg = err?.error?.message || err?.error?.Message || 'Giriş başarısız.';
      alert(msg);
      return false;
    }
  }

  async register(form: RegisterForm, isRelative: boolean): Promise<boolean> {
    if (!form.identityNumber || !form.password || !form.firstName || !form.lastName) {
      alert('T.C. kimlik no, ad, soyad ve şifre alanları zorunludur.');
      return false;
    }
    if (form.password.length < 6) {
      alert('Şifre en az 6 karakter olmalıdır.');
      return false;
    }

    try {
      const body: any = {
        identityNumber: form.identityNumber,
        password: form.password,
        firstName: form.firstName,
        lastName: form.lastName,
        relation: isRelative ? (form.relation || 'Kendisi') : 'Kendisi'
      };

      if (isRelative) {
        body.ownerTcNo = form.ownerTcNo;
        body.ownerFirstName = form.ownerFirstName;
        body.ownerLastName = form.ownerLastName;
        body.ownerRank = form.ownerRank;
      }

      await firstValueFrom(this.http.post(`${environment.apiUrl}/Auth/register`, body));
      alert('Kayıt başarıyla tamamlandı! Giriş yapabilirsiniz.');
      return true;
    } catch (err: any) {
      const msg = err?.error?.message || err?.error?.Message || 'Kayıt başarısız.';
      alert(msg);
      return false;
    }
  }

  logout(): void {
    this._isAuthenticated = false;
    this._userRole = null;
    this._loggedInUser = null;
    localStorage.removeItem('orducep_user');
    localStorage.removeItem('orducep_role');
  }
}
