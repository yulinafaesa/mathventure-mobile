import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathventure/main.dart';

void main() {
  testWidgets('Full flow test: Login, Home, Materi, and all Quiz Games', (WidgetTester tester) async {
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
    expect(find.text('Quiz Game'), findsOneWidget);

    // 3. Open Quiz Game Hub
    await tester.tap(find.text('Quiz Game'));
    await tester.pumpAndSettle();

    expect(find.byType(QuizGameMenuScreen), findsOneWidget);
    expect(find.text('Spin Game'), findsOneWidget);
    expect(find.text('Menjodohkan'), findsOneWidget);
    expect(find.text('Flash Card'), findsOneWidget);
    expect(find.text('Hasil Quiz'), findsOneWidget);
    expect(find.text('Ayo pilih satu permainan!'), findsOneWidget);

    // 4. Open Spin Game
    await tester.tap(find.text('Spin Game'));
    await tester.pumpAndSettle();

    expect(find.byType(SpinGameScreen), findsOneWidget);
    expect(find.text('Pilih roda dan jawab soal yang muncul!'), findsOneWidget);
    expect(find.text('Putar'), findsOneWidget);

    // Tap Putar
    await tester.tap(find.text('Putar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3000));

    // Tap Lanjut to go to Flash Card
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    // 5. Flash Card Screen
    expect(find.byType(FlashCardScreen), findsOneWidget);
    expect(find.text('75 + 63 = ...?'), findsOneWidget);
    expect(find.text('Berapa hasil penjumlahan ini?'), findsOneWidget);

    // Tap Lanjut to go to Menjodohkan
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();

    // 6. Menjodohkan Screen
    expect(find.byType(MenjodohkanScreen), findsOneWidget);
    expect(find.text('Hubungkan angka dengan jumlah gambar yang sesuai!'), findsOneWidget);
    expect(find.text('2 + 5'), findsOneWidget);
    expect(find.text('1 + 5'), findsOneWidget);
    expect(find.text('Cek Hasil'), findsOneWidget);

    // Tap Cek Hasil to go to Hasil Quiz
    await tester.tap(find.text('Cek Hasil'));
    await tester.pumpAndSettle();

    // 7. Hasil Quiz Screen
    expect(find.byType(HasilQuizScreen), findsOneWidget);
    expect(find.text('Kerja Bagus, Eca!'), findsOneWidget);
    expect(find.text('Skor kamu adalah 80'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);
    expect(find.text('dari 100'), findsOneWidget);
    expect(find.text('Benar'), findsOneWidget);
    expect(find.text('Salah'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
  });
}
