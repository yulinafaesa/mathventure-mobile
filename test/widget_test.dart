import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathventure/main.dart';

void main() {
  testWidgets('Full flow: Login validation, Home Screen, and Materi Screen', (WidgetTester tester) async {
    // Set viewport size suitable for mobile screen
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MathVentureApp());

    // 1. Initial splash loading
    expect(find.byType(SplashLoginScreen), findsOneWidget);

    // Fast-forward past loading timer & transition
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 1500));

    // 2. Verify empty login inputs exist
    expect(find.text('Isi Data Diri'), findsOneWidget);
    final textFields = find.byType(TextFormField);
    expect(textFields, findsNWidgets(3));

    // Try typing an unregistered name e.g. "Budi"
    await tester.enterText(textFields.at(0), 'Budi');
    await tester.enterText(textFields.at(1), '3');
    await tester.enterText(textFields.at(2), 'SD Brawijaya');
    await tester.pump();

    // Ensure button is visible & tap "Mulai Belajar"
    await tester.ensureVisible(find.text('Mulai Belajar'));
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();

    // Verify error dialog appears for unregistered user
    expect(find.text('Mohon maaf nama tidak terdaftar segera hubungi admin'), findsOneWidget);

    // Dismiss dialog
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    // Now enter valid name: "Eca"
    await tester.enterText(textFields.at(0), 'Eca');
    await tester.pump();

    // Tap "Mulai Belajar"
    await tester.ensureVisible(find.text('Mulai Belajar'));
    await tester.tap(find.text('Mulai Belajar'));
    await tester.pumpAndSettle();

    // 3. Verify Home Screen (Gambar 1)
    expect(find.text('Halo, Eca !'), findsOneWidget);
    expect(find.text('Yuk lanjutkan belajarmu'), findsOneWidget);
    expect(find.text('Materi'), findsWidgets);
    expect(find.text('Quiz Game'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Tanya AI'), findsOneWidget);

    // 4. Tap "Materi" card to navigate to Materi Screen (Gambar 2)
    await tester.tap(find.text('Materi').first);
    await tester.pumpAndSettle();

    // Verify Materi Screen elements
    expect(find.text('Mengenal Bilangan'), findsOneWidget);
    expect(find.text('55% selesai'), findsOneWidget);
    expect(find.text('Penjumlahan & Pengurangan'), findsOneWidget);
    expect(find.text('40% selesai'), findsOneWidget);
    expect(find.text('Bentuk Geometri'), findsOneWidget);
    expect(find.text('Perbandingan Ukuran'), findsOneWidget);
    expect(find.text('Pilih materi yang mau kamu pelajari hari ini!'), findsOneWidget);

    // Tap back button `<`
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Back to Home Screen
    expect(find.text('Halo, Eca !'), findsOneWidget);
  });
}
