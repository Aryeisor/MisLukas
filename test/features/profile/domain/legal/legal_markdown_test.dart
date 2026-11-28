import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mislukas/core/config/legal_documents.dart';
import 'package:mislukas/features/profile/domain/legal/legal_markdown.dart';

void main() {
  group('parseInline', () {
    test('separa negrita y texto normal', () {
      expect(parseInline('Hola **mundo** y más'), const [
        MarkdownSpan('Hola '),
        MarkdownSpan('mundo', bold: true),
        MarkdownSpan(' y más'),
      ]);
    });

    test('quita los signos de un correo entre <>', () {
      expect(parseInline('Escribe a **<a@b.co>**.'), const [
        MarkdownSpan('Escribe a '),
        MarkdownSpan('a@b.co', bold: true),
        MarkdownSpan('.'),
      ]);
    });

    test('un ** sin cierre queda como texto', () {
      expect(parseInline('a **b'), const [MarkdownSpan('a **b')]);
    });
  });

  group('parseLegalMarkdown', () {
    test('títulos, párrafos, listas y versión', () {
      final blocks = parseLegalMarkdown(
        '# Título\n'
        '\n'
        '**Versión 1 · vigente desde hoy**\n'
        '\n'
        '## 1. Sección\n'
        'Primera línea\n'
        'misma frase.\n'
        '\n'
        '- **Dato:** valor\n'
        '- Otro\n'
        'Final.\n',
      );

      expect(blocks, hasLength(7));
      expect((blocks[0] as MarkdownHeading).level, 1);
      expect((blocks[0] as MarkdownHeading).text, 'Título');
      expect(
        (blocks[1] as MarkdownVersionTag).text,
        'Versión 1 · vigente desde hoy',
      );
      expect((blocks[2] as MarkdownHeading).level, 2);
      expect((blocks[3] as MarkdownParagraph).spans, const [
        MarkdownSpan('Primera línea misma frase.'),
      ]);
      expect((blocks[4] as MarkdownListItem).spans, const [
        MarkdownSpan('Dato:', bold: true),
        MarkdownSpan(' valor'),
      ]);
      expect((blocks[5] as MarkdownListItem).spans, const [
        MarkdownSpan('Otro'),
      ]);
      expect((blocks[6] as MarkdownParagraph).spans, const [
        MarkdownSpan('Final.'),
      ]);
    });

    test('un párrafo en negrita que no es la versión sigue siendo párrafo', () {
      final blocks = parseLegalMarkdown('**Importante**');
      expect(blocks.single, isA<MarkdownParagraph>());
    });

    test('acepta saltos de línea de Windows', () {
      final blocks = parseLegalMarkdown('## A\r\nTexto\r\n\r\n- b\r\n');
      expect(blocks.map((b) => b.runtimeType), [
        MarkdownHeading,
        MarkdownParagraph,
        MarkdownListItem,
      ]);
    });
  });

  // Los archivos oficiales: cada uno tiene su versión y no le quedan signos
  // de Markdown sin interpretar.
  for (final document in LegalDocument.values) {
    test('${document.assetPath} se interpreta completo', () {
      final blocks = parseLegalMarkdown(
        File(document.assetPath).readAsStringSync(),
      );
      expect(blocks.whereType<MarkdownVersionTag>(), hasLength(1));
      expect(
        blocks.whereType<MarkdownHeading>().length,
        greaterThanOrEqualTo(10),
      );
      final texts = [
        for (final block in blocks)
          ...switch (block) {
            MarkdownParagraph(:final spans) => spans.map((s) => s.text),
            MarkdownListItem(:final spans) => spans.map((s) => s.text),
            MarkdownHeading(:final text) => [text],
            MarkdownVersionTag(:final text) => [text],
          },
      ];
      for (final text in texts) {
        expect(text, isNot(contains('**')));
        expect(text, isNot(startsWith('#')));
        expect(text, isNot(contains('<')));
      }
    });
  }

  test('la política es de la versión que se acepta al registrarse', () {
    final blocks = parseLegalMarkdown(
      File(LegalDocument.policy.assetPath).readAsStringSync(),
    );
    expect(
      blocks.whereType<MarkdownVersionTag>().single.text,
      startsWith('Versión $privacyPolicyVersion '),
    );
  });
}
