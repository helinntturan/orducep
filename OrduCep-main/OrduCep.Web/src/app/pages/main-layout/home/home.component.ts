import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ActivatedRoute } from '@angular/router';
import { DataService } from '../../../services/data.service';

@Component({
  selector: 'app-home',
  standalone: true,
  imports: [CommonModule],
  templateUrl: './home.component.html'
})
export class HomeComponent implements OnInit {
  ordueviName = '';

  constructor(
    private route: ActivatedRoute,
    private dataService: DataService
  ) {}

  async ngOnInit() {
    const ordueviId = this.route.parent?.snapshot.params['ordueviId'];
    if (ordueviId) {
      const all = await this.dataService.getAllOrduevis();
      const ord = all.find((o: any) => o.id === ordueviId);
      this.ordueviName = ord?.name || '';
    }
  }
}
