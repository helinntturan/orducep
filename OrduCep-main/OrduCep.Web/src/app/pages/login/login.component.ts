import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../services/auth.service';
import { RegisterForm } from '../../models/user.model';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './login.component.html',
})
export class LoginComponent {
  authMode: 'login' | 'register' = 'login';
  loginIdentityNo = '';
  loginPassword = '';
  registerLoading = false;
  isRelative = false;
  registerForm: RegisterForm = {
    identityNumber: '',
    password: '',
    firstName: '',
    lastName: '',
    relation: '',
    ownerTcNo: '',
    ownerFirstName: '',
    ownerLastName: '',
    ownerRank: '',
  };

  constructor(
    private authService: AuthService,
    private router: Router,
  ) {}

  async handleLogin(role: 'user' | 'admin') {
    const success = await this.authService.login(this.loginIdentityNo, this.loginPassword, role);
    if (success) {
      if (role === 'admin') {
        this.router.navigate(['/admin']);
      } else {
        this.router.navigate(['/select']);
      }
    }
  }

  async handleRegister() {
    this.registerLoading = true;
    const success = await this.authService.register(this.registerForm, this.isRelative);
    if (success) {
      this.authMode = 'login';
      this.loginIdentityNo = this.registerForm.identityNumber;
      this.loginPassword = '';
    }
    this.registerLoading = false;
  }

  setRelative(val: boolean) {
    this.isRelative = val;
    if (!val) {
      this.registerForm.relation = 'Kendisi';
    } else {
      this.registerForm.relation = '';
    }
  }
}
