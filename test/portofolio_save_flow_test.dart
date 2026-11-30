import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

import 'support/test_api.dart';

Future<void> isiPengalaman(WidgetTester tester) async {
  await isiKolom(tester, 'Nama Experience', 'Asisten Praktikum');
  await isiKolom(tester, 'Nama organisasi', 'Fasilkom UI');
  await isiKolom(tester, 'Deskripsi pengalaman', 'Mendampingi praktikum PBP.');
  await isiKolom(tester, 'Tanggal mulai', '2026-11-25');
}

Future<void> bukaDaftarDanDetail(
  WidgetTester tester, {
  required String judulDaftar,
  required String judulEntri,
}) async {
  await tester.tap(find.widgetWithText(TextButton, 'Lihat daftar'));
  await tester.pumpAndSettle();

  expect(find.widgetWithText(AppBar, judulDaftar), findsOneWidget);

  final item = find.widgetWithText(ListTile, judulEntri);
  expect(item, findsOneWidget);

  await tester.tap(item);
  await tester.pumpAndSettle();

  expect(find.widgetWithText(AppBar, judulEntri), findsOneWidget);
}

void periksaRequest(List<http.Request> requests, String path) {
  expect(
    requests.map((request) => '${request.method} ${request.url.path}').toList(),
    ['POST $path', 'GET $path'],
  );

  // POST menyertakan token, sedangkan GET daftar bersifat publik.
  expect(requests[0].headers['Authorization'], 'Token $testToken');
  expect(requests[1].headers['Authorization'], isNull);
}

void main() {
  testWidgets('Project baru muncul setelah menekan Lihat daftar', (
    tester,
  ) async {
    final requests = <http.Request>[];

    await tester.pumpWidget(
      formApp(const ProjectFormPage(), inspect: requests.add),
    );

    await isiKolom(tester, 'Nama Proyek', 'Portofolio Flutter');
    await isiKolom(tester, 'Deskripsi Proyek', 'Aplikasi portofolio pribadi.');
    await isiKolom(tester, 'Tahun', '2026');
    await tekanSave(tester);

    expect(find.text('Proyek berhasil ditambahkan!'), findsOneWidget);

    await bukaDaftarDanDetail(
      tester,
      judulDaftar: 'Daftar Proyek',
      judulEntri: 'Portofolio Flutter',
    );

    periksaRequest(requests, '/api/v1/projects/');
  });

  testWidgets('Experience baru muncul dan detail menampilkan ID dari server', (
    tester,
  ) async {
    final requests = <http.Request>[];

    await tester.pumpWidget(
      formApp(const ExperienceFormPage(), inspect: requests.add),
    );

    await isiPengalaman(tester);
    await tekanSave(tester);

    expect(find.text('Experience berhasil ditambahkan!'), findsOneWidget);

    await bukaDaftarDanDetail(
      tester,
      judulDaftar: 'Daftar Pengalaman',
      judulEntri: 'Asisten Praktikum',
    );

    periksaRequest(requests, '/api/v1/experiences/');

    expect(find.text('ID'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SelectableText &&
            widget.data == '762dde5d-f7d6-47b4-bae7-000000000001',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Token kedaluwarsa meminta login dan formulir bisa dikirim ulang', (
    tester,
  ) async {
    final postTokens = <String?>[];

    await tester.pumpWidget(
      formApp(
        const ExperienceFormPage(),
        initialToken: 'token-lama',
        inspect: (request) {
          if (request.method == 'POST' &&
              request.url.path == '/api/v1/experiences/') {
            postTokens.add(request.headers['Authorization']);
          }
        },
      ),
    );

    await isiPengalaman(tester);
    await tekanSave(tester);

    // POST pertama ditolak. Aplikasi menghapus token lama dan membuka login.
    final loginScreen = find.byType(LoginScreen);
    expect(loginScreen, findsOneWidget);

    final auth = tester.element(loginScreen).read<AuthState>();
    expect(auth.token, isNull);
    expect(postTokens, ['Token token-lama']);

    await isiKolom(tester, 'Username', 'owner');
    await isiKolom(tester, 'Password', 'test-password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
    await tester.pumpAndSettle();

    // Setelah login, isian formulir masih tersedia untuk dikirim ulang.
    expect(find.byType(ExperienceFormPage), findsOneWidget);
    expect(auth.token, testToken);
    expect(isiKolomSaatIni(tester, 'Nama Experience'), 'Asisten Praktikum');

    // Majukan waktu tes hingga SnackBar "Sesi berakhir" selesai tampil.
    // Setelah animasi penutup selesai, tombol Save dapat diketuk kembali.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);

    await tekanSave(tester);

    expect(postTokens, ['Token token-lama', 'Token $testToken']);
    expect(find.text('Experience berhasil ditambahkan!'), findsOneWidget);
  });
}
