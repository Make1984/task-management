class AppUser {
  final String id;
  final String email;
  final String displayName;

  AppUser({required this.id, required this.email, required this.displayName});

  Map<String, dynamic> toJson() {
    return {'id': id, 'email': email, 'displayName': displayName};
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      email: json['email'],
      displayName: json['displayName'],
    );
  }
}
