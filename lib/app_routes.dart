/// Nama rute bernama (named routes) untuk perpindahan antar halaman utama.
///
/// Dipakai supaya halaman profil/petunjuk/pengaturan tidak perlu meng-import
/// `main.dart` (menghindari import melingkar). Pemetaan rute -> halaman
/// ada di `MathVentureApp.onGenerateRoute` pada `main.dart`.
class AppRoutes {
  AppRoutes._();

  static const String materi = '/materi';
  static const String quiz = '/quiz';
  static const String petunjuk = '/petunjuk';
  static const String profil = '/profil';
  static const String pengaturan = '/pengaturan';
}
