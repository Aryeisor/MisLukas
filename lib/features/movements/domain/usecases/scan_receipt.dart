import '../../../../core/utils/clock.dart';
import '../entities/receipt_suggestion.dart';
import '../entities/recognized_receipt.dart';
import '../receipt/receipt_parser.dart';
import '../repositories/receipt_text_reader.dart';

/// Muestra el diagnóstico en pantalla: `--dart-define=OCR_DIAG=true`.
const bool ocrDiagnosticsEnabled = bool.fromEnvironment('OCR_DIAG');

/// Lee la foto de un recibo con el OCR del dispositivo y la convierte en una
/// sugerencia (docs/07 §7.3, RF-15, RF-16).
///
/// Nunca falla: si la imagen no se puede leer, devuelve una sugerencia vacía
/// y el usuario sigue de forma manual (RF-18). No registra el error: podría
/// incluir texto del recibo (docs/08 §8.8.5).
class ScanReceipt {
  const ScanReceipt({
    required this._reader,
    required this._clock,
    this._parser = const ReceiptParser(),
    this._diagnostics = ocrDiagnosticsEnabled,
  });

  final ReceiptTextReader _reader;
  final Clock _clock;
  final ReceiptParser _parser;
  final bool _diagnostics;

  /// Largo máximo del mensaje técnico en pantalla.
  static const int _maxMessage = 300;

  Future<ReceiptSuggestion> call(String imagePath) async {
    final today = _clock.today();
    RecognizedReceipt? text;
    try {
      text = await _reader.read(imagePath);
      final result = _parser.parse(text, today: today);
      if (!_diagnostics) return result;
      return result.withDiagnostic(
        'OCR: líneas ${text.lines.length} · '
        'filas ${buildReceiptRows(text.lines).length} · '
        'total ${result.total != null ? 'sí' : 'no'}',
      );
    } catch (error) {
      final empty = ReceiptSuggestion.empty(today);
      if (!_diagnostics) return empty;
      if (text != null) {
        // Un error del analizador puede citar el texto del recibo
        // (FormatException): solo se muestra su tipo.
        return empty.withDiagnostic(
          'OCR: error al analizar ${error.runtimeType} · '
          'líneas ${text.lines.length}',
        );
      }
      // Al fallar la lectura todavía no hay texto del recibo.
      var message = error.toString().replaceAll(RegExp(r'\s+'), ' ');
      if (message.length > _maxMessage) {
        message = message.substring(0, _maxMessage);
      }
      return empty.withDiagnostic(
        'OCR: error al leer ${error.runtimeType} · $message',
      );
    }
  }
}
