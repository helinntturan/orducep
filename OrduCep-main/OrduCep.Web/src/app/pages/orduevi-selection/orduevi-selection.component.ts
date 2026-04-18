import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { DataService } from '../../services/data.service';
import { AuthService } from '../../services/auth.service';

@Component({
  selector: 'app-orduevi-selection',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './orduevi-selection.component.html'
})
export class OrdueviSelectionComponent implements OnInit {
  searchQuery = '';
  sortBy = 'rating'; // default
  allOrduevis: any[] = [];
  userLocation: { lat: number; lng: number } | null = null;
  loading = true;

  constructor(
    private dataService: DataService,
    private authService: AuthService,
    private router: Router
  ) {}

  async ngOnInit() {
    this.allOrduevis = await this.dataService.getAllOrduevis();
    this.loading = false;
    this.initGeolocation();
  }

  initGeolocation() {
    if ('geolocation' in navigator) {
      navigator.geolocation.getCurrentPosition(
        (pos) => {
          this.userLocation = {
            lat: pos.coords.latitude,
            lng: pos.coords.longitude
          };
          this.calculateDistances();
        },
        (err) => console.warn('Location access denied', err)
      );
    }
  }

  calculateDistances() {
    if (!this.userLocation) return;
    this.allOrduevis.forEach((o) => {
      o.distance = this.getHaversineDistance(
        this.userLocation!.lat,
        this.userLocation!.lng,
        o.latitude,
        o.longitude
      );
    });
  }

  getHaversineDistance(lat1: number, lon1: number, lat2: number, lon2: number): number {
    const R = 6371; // km
    const dLat = (lat2 - lat1) * (Math.PI / 180);
    const dLon = (lon2 - lon1) * (Math.PI / 180);
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(lat1 * (Math.PI / 180)) *
        Math.cos(lat2 * (Math.PI / 180)) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  get filteredOrduevis(): any[] {
    let filtered = this.allOrduevis.filter((o: any) => {
      const q = this.searchQuery.toLowerCase();
      return (
        o.name.toLowerCase().includes(q) || (o.location || o.address || '').toLowerCase().includes(q)
      );
    });

    // Sorting logic
    return filtered.sort((a, b) => {
      switch (this.sortBy) {
        case 'rating':
          return b.averageRating - a.averageRating;
        case 'distance':
          return (a.distance || 99999) - (b.distance || 99999);
        case 'name':
          return a.name.localeCompare(b.name);
        case 'reviews':
          return b.reviewCount - a.reviewCount;
        default:
          return 0;
      }
    });
  }

  selectOrduevi(o: any) {
    this.router.navigate(['/app', o.id], { state: { ordueviName: o.name } });
  }

  logout() {
    this.authService.logout();
    this.router.navigate(['/login']);
  }
}
