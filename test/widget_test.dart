import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathventure/main.dart';

void main() {
  testWidgets('Full flow test: Login, Home, Materi with Mengenal Bilangan 3 pages, and Quiz Games', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MathVentureApp());

    // 1. Splash & Login Screen
    expect(find.byType(SplashLoginScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 1500));

    expect(find.text('Isi Data Diri'), findsOneWidget);
    final textFields = find.byType(TextFormField);
    expect(textFields, findsNWidgets(3));

    // Type registered user "Eca"
    await tester.enterText(textFields.at(0), 'Eca');
    await tester.enterText(textFields.at(1), '3');
    await tester.enterText(textFields.at(2), 'SD Brawijaya');
    await tester.pump();

    await tester.ensureVisible(find.text('Mulai Belajar'));
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();

    // 2. Home Screen
    expect(find.text('Halo, Eca !'), findsOneWidget);
    expect(find.text('Materi'), findsWidgets);

    // 3. Open Materi Screen
    await tester.tap(find.text('Materi').first);
    await tester.pumpAndSettle();

    expect(find.byType(MateriScreen), findsOneWidget);
    expect(find.text('Mengenal Bilangan'), findsOneWidget);

    // 4. Open Mengenal Bilangan -> Page 1
    await tester.tap(find.text('Mengenal Bilangan'));
    await tester.pumpAndSettle();

    expect(find.byType(MengenalBilanganDetailScreen), findsOneWidget);
    expect(find.text('Halaman 1 dari 3'), findsOneWidget);
    expect(find.text('456'), findsOneWidget);
    expect(find.text('400'), findsOneWidget);
    expect(find.text('ratusan'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('puluhan'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('satuan'), findsOneWidget);

    // Tap Lanjut -> Page 2
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Halaman 2 dari 3'), findsOneWidget);
    expect(find.text('245'), findsOneWidget);
    expect(find.text('198'), findsOneWidget);
    expect(find.text('Lihat ratusannya dulu'), findsOneWidget);
    expect(find.text('Sebelumnya'), findsOneWidget);

    // Tap Lanjut -> Page 3
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    expect(find.text('Halaman 3 dari 3'), findsOneWidget);
    expect(find.text('54'), findsOneWidget);
    expect(find.text('62'), findsOneWidget);
    expect(find.text('76'), findsOneWidget);
    expect(find.text('85'), findsOneWidget);
    expect(find.text('terkecil'), findsOneWidget);
    expect(find.text('terbesar'), findsOneWidget);
    expect(find.text('Mulai Quiz'), findsOneWidget);

    // Tap Mulai Quiz -> Opens Spin Game
    await tester.tap(find.text('Mulai Quiz'));
    await tester.pumpAndSettle();

    expect(find.byType(SpinGameScreen), findsOneWidget);
    expect(find.text('Putar'), findsOneWidget);
  });
}
