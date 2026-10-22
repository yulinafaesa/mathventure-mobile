import 'package:flutter_test/flutter_test.dart';
import 'package:mathventure/main.dart';

void main() {
  testWidgets('MathVenture initial loading smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MathVentureApp());

    // Verify that the splash screen shows up with the logo
    expect(find.byType(SplashLoginScreen), findsOneWidget);

    // Fast-forward past loading timer and transition animation
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 1500));

    // Verify that Login Screen elements appear
    expect(find.text('Isi Data Diri'), findsOneWidget);
    expect(find.text('Nama'), findsOneWidget);
    expect(find.text('Eca'), findsOneWidget);
    expect(find.text('Kelas'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Asal Sekolah'), findsOneWidget);
    expect(find.text('SD Brawijaya'), findsOneWidget);
    expect(find.text('Mulai Belajar'), findsOneWidget);
  });
}
