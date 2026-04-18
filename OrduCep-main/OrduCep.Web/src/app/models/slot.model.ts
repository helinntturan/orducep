export interface Slot {
  startTime: string;
  endTime: string;
  isAvailable: boolean;
  occupiedByUserId: string | null;
}
