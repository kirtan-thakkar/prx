import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prx_app/app.dart';

void main() {
  testWidgets('PRX app renders entry portal', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PrxApp()));
    await tester.pump();
    expect(find.text('PRX'), findsOneWidget);
    expect(find.text('TAP TO DRIVE'), findsOneWidget);
  });
}
