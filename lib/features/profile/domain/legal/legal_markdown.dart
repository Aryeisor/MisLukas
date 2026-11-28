/// Parser del subconjunto de Markdown que usan los textos legales de
/// docs/legal/ (RF-49): títulos `#` y `##`, párrafos, listas con `-`,
/// negrita `**` y correos entre `<>`. Dart puro, sin paquetes.
library;

/// Trozo de texto, en negrita o normal.
class MarkdownSpan {
  const MarkdownSpan(this.text, {this.bold = false});

  final String text;
  final bool bold;

  @override
  bool operator ==(Object other) =>
      other is MarkdownSpan && other.text == text && other.bold == bold;

  @override
  int get hashCode => Object.hash(text, bold);

  @override
  String toString() => bold ? '**$text**' : text;
}

/// Bloque del documento.
sealed class MarkdownBlock {
  const MarkdownBlock();
}

/// Título `#` (nivel 1) o `##` (nivel 2).
class MarkdownHeading extends MarkdownBlock {
  const MarkdownHeading(this.level, this.text);

  final int level;
  final String text;
}

class MarkdownParagraph extends MarkdownBlock {
  const MarkdownParagraph(this.spans);

  final List<MarkdownSpan> spans;
}

/// Elemento de una lista con `-`.
class MarkdownListItem extends MarkdownBlock {
  const MarkdownListItem(this.spans);

  final List<MarkdownSpan> spans;
}

/// Línea de versión y vigencia ("Versión 1 · vigente desde..."): un párrafo
/// todo en negrita que empieza por "Versión".
class MarkdownVersionTag extends MarkdownBlock {
  const MarkdownVersionTag(this.text);

  final String text;
}

final RegExp _heading = RegExp(r'^(#{1,2})\s+(.*)$');
final RegExp _listItem = RegExp(r'^[-*]\s+(.*)$');
final RegExp _autolink = RegExp(r'<([^<>\s]+)>');

/// Convierte [source] en bloques. Las líneas seguidas de un párrafo se unen
/// con un espacio; una línea en blanco lo termina.
List<MarkdownBlock> parseLegalMarkdown(String source) {
  final blocks = <MarkdownBlock>[];
  final paragraph = <String>[];

  void flushParagraph() {
    if (paragraph.isEmpty) return;
    final spans = parseInline(paragraph.join(' '));
    paragraph.clear();
    final isVersion =
        spans.length == 1 &&
        spans.single.bold &&
        spans.single.text.startsWith('Versión');
    blocks.add(
      isVersion
          ? MarkdownVersionTag(spans.single.text)
          : MarkdownParagraph(spans),
    );
  }

  for (final rawLine in source.split(RegExp(r'\r?\n'))) {
    final line = rawLine.trim();
    if (line.isEmpty) {
      flushParagraph();
      continue;
    }
    final heading = _heading.firstMatch(line);
    if (heading != null) {
      flushParagraph();
      blocks.add(
        MarkdownHeading(heading.group(1)!.length, heading.group(2)!.trim()),
      );
      continue;
    }
    final item = _listItem.firstMatch(line);
    if (item != null) {
      flushParagraph();
      blocks.add(MarkdownListItem(parseInline(item.group(1)!)));
      continue;
    }
    paragraph.add(line);
  }
  flushParagraph();
  return blocks;
}

/// Trozos de [text] separados por `**`. Un `**` sin cierre se deja como
/// texto. Los correos `<a@b.co>` pierden los signos.
List<MarkdownSpan> parseInline(String text) {
  final plain = text.replaceAllMapped(_autolink, (m) => m.group(1)!);
  final parts = plain.split('**');
  // Con un número par de partes, el último `**` no tiene cierre.
  final unclosed = parts.length.isEven;
  final spans = <MarkdownSpan>[];
  for (var i = 0; i < parts.length; i++) {
    final isLast = i == parts.length - 1;
    var part = parts[i];
    var bold = i.isOdd;
    if (unclosed && isLast) {
      part = '**$part';
      bold = false;
    }
    if (part.isEmpty) continue;
    // Texto normal seguido de texto normal (por un `**` sin cierre): se une.
    if (spans.isNotEmpty && spans.last.bold == bold) {
      spans[spans.length - 1] = MarkdownSpan(
        spans.last.text + part,
        bold: bold,
      );
    } else {
      spans.add(MarkdownSpan(part, bold: bold));
    }
  }
  return spans;
}
