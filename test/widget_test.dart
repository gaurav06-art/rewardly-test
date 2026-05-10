import 'package:flutter_test/flutter_test.dart';

import 'package:rewardly_clean/main.dart';

void main() {
  testWidgets('App smoke test — SplashScreen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const RewardlyApp());
    expect(find.text('Rewardly'), findsOneWidget);
  });
}
