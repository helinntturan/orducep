class User {
  final String id;
  final String name;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String identityNumber;
  final String relation;
  final String ownerFirstName;
  final String ownerLastName;
  final String ownerRank;
  final String? profileImageUrl;

  User({
    required this.id,
    required this.name,
    this.firstName = '',
    this.lastName = '',
    required this.email,
    required this.role,
    this.identityNumber = '',
    this.relation = '',
    this.ownerFirstName = '',
    this.ownerLastName = '',
    this.ownerRank = '',
    this.profileImageUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      identityNumber: json['identityNumber'] ?? '',
      relation: json['relation'] ?? '',
      ownerFirstName: json['ownerFirstName'] ?? '',
      ownerLastName: json['ownerLastName'] ?? '',
      ownerRank: json['ownerRank'] ?? '',
      profileImageUrl: json['profileImageUrl'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'role': role,
    'identityNumber': identityNumber,
    'relation': relation,
    'ownerFirstName': ownerFirstName,
    'ownerLastName': ownerLastName,
    'ownerRank': ownerRank,
    'profileImageUrl': profileImageUrl,
  };
}
