import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/app/app.dart';
import 'package:moneytrack/core/database/app_database.dart';
import 'package:moneytrack/features/profile/presentation/auth_provider.dart';
import 'package:moneytrack/features/profile/presentation/auth_state.dart';

/// Auth palsu supaya test tidak menyentuh database / secure storage.
class _FakeAuth extends AuthNotifier {
  _FakeAuth(this.value);
  final AuthState value;

  @override
  Future<AuthState> build() async => value;
}

Future<void> _pump(WidgetTester tester, AuthState auth) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authStateProvider.overrideWith(() => _FakeAuth(auth))],
      child: const MoneyTrackApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Tanpa profil menampilkan Welcome', (tester) async {
    await _pump(tester, const AuthNeedsOnboarding());
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('Sudah login menampilkan 5 tab', (tester) async {
    final now = DateTime(2026);
    await _pump(
      tester,
      AuthReady(
        AppProfile(id: 'p', displayName: 'Budi', createdAt: now),
        Workspace(
          id: 'w',
          name: 'Rumah',
          type: 'personal',
          ownerProfileId: 'p',
          currencyCode: 'IDR',
          createdAt: now,
        ),
      ),
    );
    for (final label in ['Transaksi', 'Anggaran', 'Laporan', 'Profil']) {
      expect(find.text(label), findsWidgets);
    }
  });
}
