import '../config/legal_documents.dart';

/// Rutas de la aplicación (flujo de navegación, docs/05-diseno-ui.md §5.1).
abstract final class AppRoutes {
  static const String login = '/login';

  /// "Verifica tu correo" después del registro (diagrama 5.1, C2). Recibe el
  /// correo en `extra`, no en la URL.
  static const String verifyEmail = '/verify-email';

  /// Recuperación de contraseña (pantalla 3).
  static const String recoverPassword = '/recover';

  // Pestañas de la barra inferior
  static const String home = '/home';
  static const String reports = '/reports';
  static const String simulator = '/simulator';
  static const String profile = '/profile';

  /// Eliminar la cuenta (RF-48), a pantalla completa.
  static const String deleteAccount = '/profile/delete-account';

  /// Activar el bloqueo con el bloqueo del celular (RF-46), a pantalla
  /// completa. Se abre desde Perfil.
  static const String appLock = '/profile/app-lock';

  /// Editar el nombre (RF-44, pantalla 10a). Se abre desde Perfil.
  static const String editName = '/profile/name';

  /// Cambiar la contraseña (RF-45, pantalla 10b). Se abre desde Perfil.
  static const String changePassword = '/profile/change-password';

  /// Prefijo de los documentos legales: se pueden ver sin sesión.
  static const String legalPrefix = '/profile/legal/';

  /// Política de datos o Términos de uso (RF-49, pantalla 10c). Se abre
  /// desde Perfil y desde el registro.
  static const String legalDocument = '$legalPrefix:$documentParam';

  /// Parámetro de [legalDocument] con el documento: politica o terminos.
  static const String documentParam = 'document';

  /// Ruta de [document].
  static String legalDocumentWith(LegalDocument document) =>
      '$legalPrefix${document.slug}';

  /// Presupuestos del mes (RF-52), a pantalla completa. Se abre desde Perfil.
  static const String budgets = '/profile/budgets';

  /// Bienvenida para usuarios nuevos (RF-51), a pantalla completa.
  static const String welcome = '/welcome';

  // Flujo de nuevo movimiento, a pantalla completa
  static const String newMovement = '/movements/new';

  /// Parámetro de [newMovement] con el tipo inicial: income abre Ingreso.
  static const String typeParam = 'type';

  /// Valor de [typeParam] para abrir Nuevo movimiento con Ingreso.
  static const String incomeType = 'income';

  /// Nuevo movimiento con Ingreso seleccionado.
  static String newIncome() => Uri(
    path: newMovement,
    queryParameters: {typeParam: incomeType},
  ).toString();
  static const String confirmMovement = '/movements/confirm';

  /// Foto del recibo: cámara o galería, OCR y cifrado (Fase 6A). Después
  /// abre [confirmMovement] con la foto leída en `extra`.
  static const String receiptCapture = '/movements/new/receipt';

  /// Historial de movimientos (RF-22), a pantalla completa.
  static const String history = '/movements/history';

  /// Edición de un movimiento existente (RF-23), a pantalla completa.
  static const String editMovement = '/movements/:$idParam/edit';

  /// Parámetro de [editMovement] con el identificador del movimiento.
  static const String idParam = 'id';

  /// Ruta de edición del movimiento [id].
  static String editMovementWith(String id) =>
      '/movements/${Uri.encodeComponent(id)}/edit';

  /// Parámetro de [confirmMovement] con el método de registro: photo o
  /// manual. Sin la foto leída en `extra`, photo abre [receiptCapture].
  static const String methodParam = 'method';

  /// Galería de componentes, solo en modo debug.
  static const String devComponents = '/dev/components';
}
