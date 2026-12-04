import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/app/app.dart';

void main() {
  testWidgets('App shell menampilkan 5 tab', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MoneyTrackApp()));
    await tester.pumpAndSettle();

    expect(find.text('Transaksi'), findsWidgets);
    expect(find.text('Anggaran'), findsWidgets);
    expect(find.text('Laporan'), findsWidgets);
    expect(find.text('Profil'), findsWidgets);
  });
}