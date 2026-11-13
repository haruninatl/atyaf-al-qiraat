import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/app.dart';

void main() {
  testWidgets('Home presents the approved learning hierarchy', (tester) async {
    await tester.pumpWidget(const AtyafApp());
    expect(find.text('Explore Variants'), findsOneWidget);
    expect(find.text('Variant'), findsOneWidget);
    expect(find.text('Meaning'), findsOneWidget);
    expect(find.text('Understanding'), findsOneWidget);
  });

  testWidgets('Home does not invent scholarly examples or verification', (tester) async {
    await tester.pumpWidget(const AtyafApp());
    expect(find.textContaining('مَٰلِكِ'), findsNothing);
    expect(find.textContaining('Verified'), findsNothing);
    expect(find.textContaining('Meaning Insight Available'), findsNothing);
  });
}
