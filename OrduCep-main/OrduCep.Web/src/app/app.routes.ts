import { Routes } from '@angular/router';
import { LoginComponent } from './pages/login/login.component';
import { OrdueviSelectionComponent } from './pages/orduevi-selection/orduevi-selection.component';
import { AdminComponent } from './pages/admin/admin.component';
import { MainLayoutComponent } from './pages/main-layout/main-layout.component';
import { HomeComponent } from './pages/main-layout/home/home.component';
import { FacilityComponent } from './pages/main-layout/facility/facility.component';
import { ProfileComponent } from './pages/main-layout/profile/profile.component';

export const routes: Routes = [
  { path: '', redirectTo: 'login', pathMatch: 'full' },
  { path: 'login', component: LoginComponent },
  { path: 'select', component: OrdueviSelectionComponent },
  { path: 'admin', component: AdminComponent },
  {
    path: 'app/:ordueviId',
    component: MainLayoutComponent,
    children: [
      { path: '', redirectTo: 'home', pathMatch: 'full' },
      { path: 'home', component: HomeComponent },
      { path: 'facility/:facilityId', component: FacilityComponent },
      { path: 'profile', component: ProfileComponent },
    ],
  },
  { path: '**', redirectTo: 'login' },
];
