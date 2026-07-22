import 'package:flutter_test/flutter_test.dart';
import 'package:memorylens/main.dart';

void main() {
  testWidgets('App should render splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MemoryLensApp());
    await tester.pump();
    
    expect(find.text('MemoryLens_'), findsOneWidget);
  });
}
