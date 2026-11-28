import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/core/config/legal_documents.dart';
import 'package:mislukas/core/widgets/widgets.dart';
import 'package:mislukas/features/profile/presentation/legal/legal_document_screen.dart';

import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/pump_screen.dart';

void main() {
  testWidgets('muestra la política desde el asset, con la versión destacada', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const LegalDocumentScreen(document: LegalDocument.policy),
    );

    expect(find.text('Política de datos'), findsOneWidget);
    expect(
      find.widgetWithText(
        AppBadge,
        'Versión 1 · vigente desde el 30 de noviembre de 2026',
      ),
      findsOneWidget,
    );
    expect(find.text('1. Responsable del tratamiento'), findsOneWidget);
    // La negrita no deja signos de Markdown.
    expect(find.textContaining('**'), findsNothing);
  });

  testWidgets('se lee sin sesión (no depende de la cuenta)', (tester) async {
    await pumpScreen(
      tester,
      const LegalDocumentScreen(document: LegalDocument.terms),
      auth: FakeAuthRepository(),
    );
    expect(find.text('Términos de uso'), findsOneWidget);
    expect(find.text('1. Qué es MisLukas'), findsOneWidget);
  });

  for (final document in LegalDocument.values) {
    testWidgets(
      '${document.title}: sin overflow en 320 x 640 con texto al 130%',
      (tester) async {
        useSmallScreen(tester);
        await pumpScreen(tester, LegalDocumentScreen(document: document));
        await expectNoOverflowWhileScrolling(tester);
        // Se llega al final del documento.
        await tester.scrollUntilVisible(
          find.textContaining('10. Cambios'),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
