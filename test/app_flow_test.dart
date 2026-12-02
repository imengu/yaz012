import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seyyah/data/trip_repository.dart';
import 'package:seyyah/main.dart';
import 'package:seyyah/screens/results/trip_card.dart';
import 'package:seyyah/state/app_state.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  Future<AppState> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final state = AppState(repository: TripRepository(latency: Duration.zero));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: state, child: const SeyyahApp()),
    );
    await tester.pumpAndSettle();
    return state;
  }

  testWidgets('ana ekran açılır ve arama yapılır', (tester) async {
    await pumpApp(tester);

    expect(find.text('Nereye gidiyoruz?'), findsOneWidget);
    expect(find.text('Otobüs Seferi Ara'), findsOneWidget);

    await tester.tap(find.text('Yarın'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Otobüs Seferi Ara'));
    await tester.pumpAndSettle();

    expect(find.textContaining('sefer bulundu'), findsOneWidget);
    expect(find.byType(TripCard), findsWidgets);
  });

  testWidgets('ulaşım türü değişince buton metni değişir', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Uçak'));
    await tester.pumpAndSettle();
    expect(find.text('Uçak Seferi Ara'), findsOneWidget);
  });

  testWidgets('biletlerim sekmesinde örnek biletler görünür', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Biletlerim').last);
    await tester.pumpAndSettle();
    expect(find.text('Yaklaşan (1)'), findsOneWidget);
    expect(find.text('SY4K7M'), findsOneWidget);
  });
}
