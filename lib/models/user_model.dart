class UserModel {
  final String fullName;
  final String email;

  /// ID unik akun (uid Firebase). Dipakai sebagai kunci penyimpanan data
  /// pengguna (riwayat analisis, janji, dan rutinitas).
  final String username;

  const UserModel({
    required this.fullName,
    required this.email,
    required this.username,
  });
}