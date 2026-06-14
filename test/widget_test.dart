import 'package:data_vault/src/app/data_vault_app.dart';
import 'package:data_vault/src/infrastructure/local/in_memory_vault_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the vault dashboard shell', (tester) async {
    await tester.pumpWidget(
      DataVaultApp(repositoryBuilder: (_) => InMemoryVaultRepository.seeded()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'test password');
    await tester.tap(find.text('Unlock vault'));
    await tester.pumpAndSettle();

    expect(find.text('Data Vault'), findsOneWidget);
    expect(
      find.text('Search passwords, notes, IDs, and payments'),
      findsOneWidget,
    );
    expect(find.text('Passwords'), findsOneWidget);
    expect(find.text('Important IDs'), findsOneWidget);
    expect(find.text('Upcoming payments'), findsOneWidget);
    expect(find.text('Vault status'), findsOneWidget);
  });
}
