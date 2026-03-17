class User {
  final String id;
  final String firstName;
  final String lastName;
  final String identityNumber;
  final String relation;
  final String ownerTcNo;
  final String ownerFirstName;
  final String ownerLastName;
  final String ownerRank;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.identityNumber,
    required this.relation,
    required this.ownerTcNo,
    required this.ownerFirstName,
    required this.ownerLastName,
    required this.ownerRank,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      identityNumber: json['identityNumber'] ?? '',
      relation: json['relation'] ?? '',
      ownerTcNo: json['ownerTcNo'] ?? '',
      ownerFirstName: json['ownerFirstName'] ?? '',
      ownerLastName: json['ownerLastName'] ?? '',
      ownerRank: json['ownerRank'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'identityNumber': identityNumber,
      'relation': relation,
      'ownerTcNo': ownerTcNo,
      'ownerFirstName': ownerFirstName,
      'ownerLastName': ownerLastName,
      'ownerRank': ownerRank,
    };
  }
}

class RegisterForm {
  String identityNumber;
  String password;
  String firstName;
  String lastName;
  String relation;
  String ownerTcNo;
  String ownerFirstName;
  String ownerLastName;
  String ownerRank;

  RegisterForm({
    required this.identityNumber,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.relation,
    required this.ownerTcNo,
    required this.ownerFirstName,
    required this.ownerLastName,
    required this.ownerRank,
  });

  Map<String, dynamic> toJson() {
    return {
      'identityNumber': identityNumber,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'relation': relation,
      if (ownerTcNo.isNotEmpty) 'ownerTcNo': ownerTcNo,
      if (ownerFirstName.isNotEmpty) 'ownerFirstName': ownerFirstName,
      if (ownerLastName.isNotEmpty) 'ownerLastName': ownerLastName,
      if (ownerRank.isNotEmpty) 'ownerRank': ownerRank,
    };
  }
}
