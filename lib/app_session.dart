import 'api_service.dart';

/// Menyimpan data siswa yang sedang login (di memori selama aplikasi berjalan).
class AppSession {
  AppSession._();

  static UserModel? _user;

  static UserModel? get user => _user;
  static bool get isLoggedIn => _user != null;

  static String get nama => _user?.nama ?? '';
  static String get kelas => _user?.kelas ?? '3 SD';
  static String get sekolah => _user?.sekolah ?? '';

  static void start(UserModel user) {
    _user = user;
  }

  /// Memperbarui data siswa setelah profil diubah.
  static void update({String? nama, String? kelas, String? sekolah}) {
    final current = _user;
    if (current == null) return;
    _user = UserModel(
      id: current.id,
      nama: nama ?? current.nama,
      kelas: kelas ?? current.kelas,
      sekolah: sekolah ?? current.sekolah,
      token: current.token,
    );
  }

  static void clear() {
    _user = null;
  }
}
