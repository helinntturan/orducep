export interface User {
  id?: string;
  firstName: string;
  lastName: string;
  identityNumber?: string;
  relation?: string;
  ownerTcNo?: string;
  ownerFirstName?: string;
  ownerLastName?: string;
  ownerRank?: string;
}

export interface RegisterForm {
  identityNumber: string;
  password: string;
  firstName: string;
  lastName: string;
  relation: string;
  ownerTcNo: string;
  ownerFirstName: string;
  ownerLastName: string;
  ownerRank: string;
}
