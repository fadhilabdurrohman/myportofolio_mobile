import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/portofolio_lists.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

import 'support/test_api.dart';

void main() {
  final sections = <String, Widget>{
    'projects': const ProjectListScreen(),
    'experiences': const ExperienceListScreen(),
  };

  for (final section in sections.entries) {
    testWidgets('${section.key} mengikuti status bintang pengguna aktif', (
      tester,
    ) async {
      final headers = <String?>[];

      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path == '/api/v1/auth/token/') {
            return jsonResponse({'token': testToken}, 200);
          }

          expect(request.url.path, '/api/v1/${section.key}/');

          final token = request.headers['Authorization'];
          headers.add(token);

          return jsonResponse([
            {
              'id': 'uuid-privat',
              'title': 'Entri PBP',
              'description': 'Deskripsi',
              'project_type': 'web',
              'year': 2026,
              'organization': 'Fasilkom',
              'started_at': '2026-11-01',
              'star_count': 2,
              'is_starred': token == 'Token $testToken',
              'starred_by_names': 'nama-privat',
            },
          ], 200);
        }),
      );

      final auth = AuthState(api);
      addTearDown(api.close);
      addTearDown(auth.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<ApiClient>.value(value: api),
            ChangeNotifierProvider<AuthState>.value(value: auth),
          ],
          child: MaterialApp(home: section.value),
        ),
      );

      Future<void> checkDetail(String expected) async {
        await tester.pumpAndSettle();
        await tester.tap(find.text('Entri PBP'));
        await tester.pumpAndSettle();

        expect(find.text('ID'), findsNothing);
        expect(find.text('uuid-privat'), findsNothing);

        await tester.scrollUntilVisible(
          find.text('Status bintang'),
          180,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );

        final status = find.widgetWithText(ListTile, 'Status bintang');
        final value = find.descendant(
          of: status,
          matching: find.byType(SelectableText),
        );

        expect(tester.widget<SelectableText>(value).data, expected);
        expect(find.text('Pemberi bintang'), findsNothing);
        expect(find.text('nama-privat'), findsNothing);

        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      await checkDetail('Tidak');

      await auth.login('owner', 'password');
      await checkDetail('Ya');

      auth.clearIfCurrent(testToken);
      await checkDetail('Tidak');

      expect(headers, [null, 'Token $testToken', null]);
    });
  }
}
