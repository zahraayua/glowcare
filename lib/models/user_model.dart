class UserModel {
  final String fullName;
  final String email;
  final String username;
  final String password;

  UserModel({
    required this.fullName,
    required this.email,
    required this.username,
    required this.password,
  });
}

// Penyimpanan sederhana di memori (tanpa database)
class UserStore {
  static final List<UserModel> users = [
    // Akun contoh agar bisa langsung login
    UserModel(
      fullName: 'Mahasiswa Contoh',
      email: 'mahasiswa@email.com',
      username: 'mahasiswa',
      password: '123456',
    ),
  ];

  static UserModel? login(String input, String password) {
    for (final u in users) {
      if ((u.username == input || u.email == input) &&
          u.password == password) {
        return u;
      }
    }
    return null;
  }

  static bool isUsernameTaken(String username) =>
      users.any((u) => u.username == username);

  static bool isEmailTaken(String email) =>
      users.any((u) => u.email == email);
}