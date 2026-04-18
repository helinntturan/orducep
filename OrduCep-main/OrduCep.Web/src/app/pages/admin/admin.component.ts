import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { DataService } from '../../services/data.service';
import { AuthService } from '../../services/auth.service';

@Component({
  selector: 'app-admin',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './admin.component.html',
})
export class AdminComponent implements OnInit {
  adminSearchQuery = '';
  editingOrdueviId: string | null = null;
  editingFacility: any = null;

  newOrdueviName = '';
  newOrdueviLoc = '';

  newFacilityName = '';
  newFacilityIsAppointment = 'false';
  newFacilityOpen = '';
  newFacilityClose = '';

  allOrduevis: any[] = [];
  currentFacilities: any[] = [];

  days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  constructor(
    private dataService: DataService,
    private authService: AuthService,
    private router: Router,
  ) {}

  async ngOnInit() {
    this.allOrduevis = await this.dataService.getAllOrduevis();
  }

  get filteredAdminOrduevis(): any[] {
    const q = this.adminSearchQuery.toLowerCase();
    return this.allOrduevis.filter((o: any) =>
      o.name.toLowerCase().includes(q) || (o.location || o.address || '').toLowerCase().includes(q)
    );
  }

  get currentEditingObj(): any {
    return this.allOrduevis.find((o: any) => o.id === this.editingOrdueviId);
  }

  handleAddOrduevi() {
    // Backend'de admin CRUD endpoint'leri henüz yok
    alert('Bu özellik backend entegrasyonu sonrasında aktif olacaktır.');
  }

  handleDeleteOrduevi(id: string) {
    alert('Bu özellik backend entegrasyonu sonrasında aktif olacaktır.');
  }

  async openManage(ordueviId: string) {
    this.editingOrdueviId = ordueviId;
    this.currentFacilities = await this.dataService.getFacilities(ordueviId);
  }

  handleAddFacility() {
    alert('Bu özellik backend entegrasyonu sonrasında aktif olacaktır.');
  }

  openEditFacility(fac: any) {
    this.editingFacility = JSON.parse(JSON.stringify(fac));
  }

  saveEditFacility() {
    alert('Bu özellik backend entegrasyonu sonrasında aktif olacaktır.');
    this.editingFacility = null;
  }

  addStaff() {
    if (!this.editingFacility) return;
    if (!this.editingFacility.staff) this.editingFacility.staff = [];
    this.editingFacility.staff.push('');
  }

  removeStaff(idx: number) {
    if (!this.editingFacility) return;
    this.editingFacility.staff.splice(idx, 1);
  }

  addServiceRow() {
    if (!this.editingFacility) return;
    if (!this.editingFacility.services) this.editingFacility.services = [];
    this.editingFacility.services.push({ serviceName: '', price: '' });
  }

  removeService(idx: number) {
    if (!this.editingFacility) return;
    this.editingFacility.services.splice(idx, 1);
  }

  toggleClosedDay(day: string) {
    if (!this.editingFacility || !this.editingFacility.hours) return;
    if (!this.editingFacility.hours.closedDays) this.editingFacility.hours.closedDays = [];
    const idx = this.editingFacility.hours.closedDays.indexOf(day);
    if (idx > -1) {
      this.editingFacility.hours.closedDays.splice(idx, 1);
    } else {
      this.editingFacility.hours.closedDays.push(day);
    }
  }

  isDayClosed(day: string): boolean {
    return this.editingFacility?.hours?.closedDays?.includes(day) || false;
  }

  handleImageUpload(event: Event) {
    const input = event.target as HTMLInputElement;
    const file = input.files?.[0];
    if (!file || !this.editingFacility) return;
    if (!file.type.startsWith('image/')) {
      alert('Lütfen geçerli bir görsel dosyası seçin.');
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      alert("Dosya boyutu 5MB'dan küçük olmalıdır.");
      return;
    }
    const reader = new FileReader();
    reader.onload = (ev) => {
      if (this.editingFacility) {
        this.editingFacility.image = ev.target?.result as string;
      }
    };
    reader.readAsDataURL(file);
  }

  logout() {
    this.authService.logout();
    this.router.navigate(['/login']);
  }

  trackByIdx(index: number): number {
    return index;
  }
}
