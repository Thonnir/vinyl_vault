import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vinyl_vault/main.dart';

void main() {
  testWidgets('opens the empty collection in Slovak', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      VinylVaultApp(prefs: await SharedPreferences.getInstance()),
    );
    expect(find.text('Vinyl Vault'), findsOneWidget);
    expect(find.text('Zbierka je zatiaľ prázdna.'), findsOneWidget);
  });
  testWidgets('shows restored collection size on startup', (tester) async {
    SharedPreferences.setMockInitialValues({
      'albums': '[{"id":"1","title":"Moon","artist":"Band","status":"owned"}]',
    });
    await tester.pumpWidget(
      VinylVaultApp(prefs: await SharedPreferences.getInstance()),
    );
    expect(find.text('Počet albumov: 1'), findsOneWidget);
  });
}
