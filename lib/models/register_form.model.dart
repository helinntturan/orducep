class RegisterForm {
  String firstName;
  String lastName;
  String identityNumber;
  String password;
  String relation;
  String? ownerTcNo;
  String? ownerFirstName;
  String? ownerLastName;
  String? ownerRank;

  RegisterForm({
    required this.firstName,
    required this.lastName,
    required this.identityNumber,
    required this.password,
    required this.relation,
    this.ownerTcNo,
    this.ownerFirstName,
    this.ownerLastName,
    this.ownerRank,
  });
}
