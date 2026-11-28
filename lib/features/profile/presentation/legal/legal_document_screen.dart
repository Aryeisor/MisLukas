import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/legal_documents.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/presentation/widgets/auth_flow_scaffold.dart';
import '../../domain/legal/legal_markdown.dart';

/// Bloques de un documento legal, leídos del asset: no necesita conexión.
/// Sin la caché de rootBundle: el provider ya guarda el resultado mientras se
/// usa, y un Future guardado entre pruebas de widgets no termina nunca.
final legalDocumentProvider =
    FutureProvider.family<List<MarkdownBlock>, LegalDocument>(
      (ref, document) async => parseLegalMarkdown(
        await rootBundle.loadString(document.assetPath, cache: false),
      ),
    );

/// Política de datos o Términos de uso (pantalla 10c, RF-49). Se abre desde
/// el Perfil y desde el registro, con o sin sesión.
class LegalDocumentScreen extends ConsumerWidget {
  const LegalDocumentScreen({super.key, required this.document});

  final LegalDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocks = ref.watch(legalDocumentProvider(document));
    return AuthFlowScaffold(
      title: document.title,
      children: switch (blocks) {
        AsyncData(:final value) => [
          for (final block in value) _LegalBlock(block),
        ],
        AsyncError() => const [
          AppEmptyState(
            icon: Icons.description_outlined,
            title: 'No pudimos abrir el documento',
            description: 'Intenta de nuevo en un momento.',
          ),
        ],
        _ => const [Center(child: CircularProgressIndicator())],
      },
    );
  }
}

class _LegalBlock extends StatelessWidget {
  const _LegalBlock(this.block);

  final MarkdownBlock block;

  static TextSpan _rich(List<MarkdownSpan> spans) => TextSpan(
    children: [
      for (final span in spans)
        TextSpan(
          text: span.text,
          style: span.bold
              ? const TextStyle(fontWeight: FontWeight.w600)
              : null,
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return switch (block) {
      MarkdownVersionTag(:final text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppBadge(label: text),
        ),
      ),
      MarkdownHeading(:final level, :final text) => Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.md,
          bottom: AppSpacing.sm,
        ),
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: level == 1 ? textTheme.titleLarge : textTheme.titleMedium,
          ),
        ),
      ),
      MarkdownParagraph(:final spans) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Text.rich(_rich(spans), style: textTheme.bodyMedium),
      ),
      MarkdownListItem(:final spans) => Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Text('•  ', style: textTheme.bodyMedium)),
            Expanded(
              child: Text.rich(_rich(spans), style: textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    };
  }
}
