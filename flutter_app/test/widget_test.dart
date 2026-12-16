import 'package:flutter_test/flutter_test.dart';
import 'package:smartdoctor_user/main.dart';

void main() {
  testWidgets('SmartDoctor Patient Login renders cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartDoctorUserApp());
    expect(find.text('Patient Login'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
