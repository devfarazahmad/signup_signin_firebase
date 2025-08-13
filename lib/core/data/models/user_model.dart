class UserModel {
  final String? id;
  final String fullName;
  final String userName;
  final String email;
  final String bio;

  UserModel({
    this.id,
    required this.fullName,
    required this.userName,
    required this.email,
    required this.bio,
  });

  UserModel copyWith({
    String? id,
    String? fullName,
    String? userName,
    String? email,
    String? bio,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      bio: bio ?? this.bio,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'userName': userName,
      'email': email,
      'bio': bio,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      fullName: map['fullName'] ?? '',
      userName: map['userName'] ?? '',
      email: map['email'] ?? '',
      bio: map['bio'] ?? '',
    );
  }
}
