import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterOutlet, ActivatedRoute, NavigationEnd } from '@angular/router';
import { filter } from 'rxjs/operators';
import { AuthService } from '../../services/auth.service';
import { DataService } from '../../services/data.service';

@Component({
  selector: 'app-main-layout',
  standalone: true,
  imports: [CommonModule, RouterOutlet],
  templateUrl: './main-layout.component.html'
})
export class MainLayoutComponent implements OnInit {
  isSidebarOpen = false;
  ordueviId = '';
  ordueviName = '';
  facilities: any[] = [];
  currentView = 'home';

  constructor(
    public authService: AuthService,
    private dataService: DataService,
    private router: Router,
    private route: ActivatedRoute
  ) {}

  async ngOnInit() {
    this.route.params.subscribe(async params => {
      this.ordueviId = params['ordueviId'];
      if (this.ordueviId) {
        this.facilities = await this.dataService.getFacilities(this.ordueviId);
        // Orduevi adını navigation state'den veya API'den al
        const navState = this.router.getCurrentNavigation()?.extras?.state;
        if (navState && navState['ordueviName']) {
          this.ordueviName = navState['ordueviName'];
        } else {
          const all = await this.dataService.getAllOrduevis();
          const ord = all.find((o: any) => o.id === this.ordueviId);
          this.ordueviName = ord?.name || 'OrduCep';
        }
      }
    });

    // Track current view from child route
    this.router.events.pipe(
      filter(event => event instanceof NavigationEnd)
    ).subscribe(() => {
      const childRoute = this.route.firstChild;
      if (childRoute) {
        childRoute.params.subscribe(params => {
          if (params['facilityId']) {
            this.currentView = params['facilityId'];
          }
        });
        childRoute.url.subscribe(segments => {
          if (segments.length > 0) {
            if (segments[0].path === 'home') this.currentView = 'home';
            else if (segments[0].path === 'profile') this.currentView = 'profile';
            else if (segments[0].path === 'facility') this.currentView = 'facility';
          }
        });
      }
    });
  }

  navigateTo(view: string) {
    this.currentView = view;
    this.isSidebarOpen = false;
    if (view === 'home') {
      this.router.navigate(['/app', this.ordueviId, 'home']);
    } else if (view === 'profile') {
      this.router.navigate(['/app', this.ordueviId, 'profile']);
    } else {
      this.router.navigate(['/app', this.ordueviId, 'facility', view]);
    }
  }

  changeOrduevi() {
    this.router.navigate(['/select']);
  }

  logout() {
    this.authService.logout();
    this.router.navigate(['/login']);
  }
}
