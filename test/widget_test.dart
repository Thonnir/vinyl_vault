import 'package:flutter_test/flutter_test.dart';
import 'package:vinyl_vault/main.dart';

void main() {
  testWidgets('opens the empty collection in Slovak', (tester) async {
    await tester.pumpWidget(const VinylVaultApp());
    expect(find.text('Vinyl Vault'), findsOneWidget);
    expect(find.text('Zbierka je zatiaľ prázdna.'), findsOneWidget);
  });
}
