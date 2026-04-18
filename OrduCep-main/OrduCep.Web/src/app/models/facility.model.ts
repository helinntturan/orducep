export interface FacilityService {
  name: string;
  price: string;
  time?: string;
}

export interface FacilityHours {
  weekdayOpen: string;
  weekdayClose: string;
  weekendOpen?: string;
  weekendClose?: string;
  weekendClosed?: boolean;
  closedDays?: string[];
}

export interface Facility {
  id: string;
  name: string;
  isAppointmentBased: boolean;
  type: 'appointment' | 'walk-in';
  image: string;
  desc: string;
  services: FacilityService[];
  staff: string[];
  hours: FacilityHours;
}
