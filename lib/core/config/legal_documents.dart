/// Documentos legales de MisLukas (RF-49, docs/08 §8.9.1). El texto oficial
/// está en docs/legal/ y se incluye en la app como asset (pubspec.yaml).
library;

/// Versión de la política de tratamiento de datos que acepta el usuario al
/// registrarse. Se guarda en `perfiles.politica_version`; debe coincidir con
/// el archivo de [LegalDocument.policy].
const String privacyPolicyVersion = '1';

/// Documento legal que se puede abrir en /profile/legal/:document.
enum LegalDocument {
  policy(
    slug: 'politica',
    title: 'Política de datos',
    assetPath: 'docs/legal/MisLukas_Politica_v$privacyPolicyVersion.md',
  ),
  terms(
    slug: 'terminos',
    title: 'Términos de uso',
    assetPath: 'docs/legal/MisLukas_Terminos_v1.md',
  );

  const LegalDocument({
    required this.slug,
    required this.title,
    required this.assetPath,
  });

  /// Parte de la ruta: /profile/legal/politica.
  final String slug;
  final String title;
  final String assetPath;

  /// Documento de [slug], o null si no existe.
  static LegalDocument? fromSlug(String? slug) {
    for (final document in values) {
      if (document.slug == slug) return document;
    }
    return null;
  }
}
