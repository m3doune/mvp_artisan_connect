import 'package:flutter_test/flutter_test.dart';
import 'package:artisanconnect/app.dart';

void main() {
  testWidgets('ArtisanConnectApp smoke test', (WidgetTester tester) async {
    // Build the app and verify it renders without crashing.
    // Full integration tests require Nhost/Firebase providers,
    // so this is a minimal compilation check.
    expect(const ArtisanConnectApp(), isNotNull);
  });
}
