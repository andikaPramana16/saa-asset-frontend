class User {
  final int idUser;
  final int idRole;
  final int idStatusUser;
  final String username;
  final String namaUser;
  final String email;
  final String noKontak;
  final String nik;

  const User({
    required this.idUser,
    required this.idRole,
    required this.idStatusUser,
    required this.username,
    required this.namaUser,
    required this.email,
    required this.noKontak,
    required this.nik,
  });

  // Respons /user memakai camelCase
  factory User.fromJson(Map<String, dynamic> json) => User(
        idUser: json['idUser'] as int,
        idRole: (json['idRole'] ?? 0) as int,
        idStatusUser: (json['idStatusUser'] ?? 0) as int,
        username: (json['username'] ?? '') as String,
        namaUser: (json['namaUser'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        noKontak: (json['noKontak'] ?? '') as String,
        nik: (json['nik'] ?? '') as String,
      );

  /// Banyak user belum mengisi namaUser, jadi pakai username sebagai cadangan.
  String get namaTampil => namaUser.isNotEmpty ? namaUser : username;
}
