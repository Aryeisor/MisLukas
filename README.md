# MisLukas

**Controla tus lukas en un solo lugar**

Aplicación móvil de finanzas personales para Colombia. El usuario registra sus gastos e ingresos (por foto del recibo con OCR o de forma manual), ve en qué se va su dinero mes a mes y proyecta cuánto podría ahorrar. "Lukas" es la forma coloquial de decir miles de pesos en Colombia.

Proyecto final de la asignatura **Diseño Móvil** (Ingeniería de Software), desarrollado en Flutter. Versión actual: **MVP**, Fase 6 de desarrollo.

![Flutter](https://img.shields.io/badge/Flutter-%E2%89%A53.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13.4-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Backend-Supabase-3FCF8E?logo=supabase&logoColor=white)
![Plataforma](https://img.shields.io/badge/Plataforma-Android-3DDC84?logo=android&logoColor=white)

## Tabla de contenido

- [¿Qué es MisLukas?](#qué-es-mislukas)
- [Funcionalidades del MVP](#funcionalidades-del-mvp)
- [Capturas de pantalla](#capturas-de-pantalla)
- [Arquitectura](#arquitectura)
- [Estructura de carpetas](#estructura-de-carpetas)
- [Modelo de datos](#modelo-de-datos)
- [Sincronización sin conexión](#sincronización-sin-conexión)
- [Seguridad y privacidad](#seguridad-y-privacidad)
- [Cómo ejecutarla](#cómo-ejecutarla)
- [Base de datos](#base-de-datos)
- [Pruebas](#pruebas)
- [Compilar un APK de prueba](#compilar-un-apk-de-prueba)
- [Documentación](#documentación)
- [Flujo de trabajo del equipo](#flujo-de-trabajo-del-equipo)
- [Equipo y contexto académico](#equipo-y-contexto-académico)
- [Estado del proyecto y limitaciones conocidas](#estado-del-proyecto-y-limitaciones-conocidas)

## ¿Qué es MisLukas?

En Colombia, el 94% de las personas dice planificar su presupuesto, pero solo el 23% sabe exactamente cuánto gastó la semana anterior (encuesta del Banco Mundial sobre capacidades financieras). El registro manual de gastos se abandona porque exige detenerse después de cada compra, y el efecto del ahorro a futuro casi nunca se visualiza, lo que desmotiva ahorrar.

MisLukas responde a esos tres problemas con un ciclo de tres pasos:

1. **Registrar**: un gasto se registra tomándole una foto al recibo (la app extrae el valor y sugiere la categoría con OCR en el propio celular) o de forma manual.
2. **Entender**: la pantalla de inicio muestra el disponible del mes y alertas de presupuesto, y los reportes agrupan los gastos por categoría y los comparan con el mes anterior.
3. **Proyectar**: el simulador de ahorro calcula cuánto acumularía el usuario en uno o varios años, con y sin interés, a partir de su ahorro promedio real.

Más contexto en [`docs/01-introduccion.md`](docs/01-introduccion.md) y [`docs/02-problema-justificacion.md`](docs/02-problema-justificacion.md).

## Funcionalidades del MVP

#### Cuenta y acceso

- Registro con nombre, correo y contraseña, con verificación del correo mediante un código de 6 dígitos.
- Inicio de sesión con correo y contraseña, y recuperación de contraseña con código de un solo uso.
- Desbloqueo de la app con la huella, el rostro o el PIN del propio celular (`local_auth`), activable desde el Perfil; sin PIN propio de la aplicación.
- "Cerrar sesión" que conserva la sesión (para volver a entrar con huella, rostro o PIN) o que borra todos los datos del celular.
- Eliminación de cuenta desde la app, con reautenticación con contraseña.
- Bienvenida guiada para usuarios nuevos: registrar los primeros ingresos y, opcionalmente, los primeros presupuestos.

#### Perfil y apariencia

- Cambio de nombre y de contraseña (al cambiarla se cierran las sesiones de los demás dispositivos).
- Política de tratamiento de datos y términos de uso, disponibles sin sesión y sin conexión, desde el Perfil y el registro.
- Modo claro y oscuro: automático según el celular, o fijo desde Inicio y Perfil › Apariencia.

#### Movimientos

- Registro de gastos por foto del recibo (cámara propia o galería), con lectura automática del total, el comercio y la categoría sugerida mediante `google_mlkit_text_recognition`.
- Registro manual de gastos e ingresos, con fecha seleccionable (sin fechas futuras).
- Edición y eliminación de movimientos.
- Historial agrupado por mes, con totales de ingresos y gastos, y filtros por tipo (gasto/ingreso) y por categoría.
- Imágenes de recibos cifradas en el dispositivo (AES-256-GCM).

#### Presupuestos y alertas

- Presupuesto mensual por categoría de gasto, con barra de variación que cambia de color al 75% y al 100% del límite.
- Continuidad de presupuestos entre meses (se copian del mes anterior si el usuario no definió otros).
- Alertas de presupuesto al 75% y al 100% del límite, con notificaciones locales (sin montos en el texto).

#### Reportes

- Gráfico de dona con los gastos del mes por categoría.
- Comparación de gasto mensual con el mes anterior, por categoría.

#### Simulador

- Proyección del ahorro a 1-10 años, sin interés y con interés (7% EA), a partir del ahorro promedio de los últimos 3 meses.
- Escenario con un aporte mensual adicional.

#### Funcionamiento sin conexión

- Toda la app lee y escribe siempre en una base de datos local (Drift/SQLite); Supabase es respaldo y sincronización.
- Cola de sincronización con reintentos y reconexión automática al recuperar la red (`connectivity_plus`).
- Indicador de "Sin conexión" y de movimientos pendientes de sincronizar.

#### Seguridad

- Base de datos local cifrada con SQLite3MultipleCiphers.
- Tokens de sesión y claves de cifrado solo en `flutter_secure_storage` (Keystore/Keychain).
- Row Level Security en todas las tablas de Supabase.
- Aviso y borrado de los datos locales al detectar que entró un usuario distinto en el mismo celular.

**Fuera del MVP / trabajo futuro** (de [`docs/01-introduccion.md`](docs/01-introduccion.md) y [`docs/08-seguridad.md`](docs/08-seguridad.md)):

- Inicio de sesión con Google y con Apple.
- Autenticación en dos pasos (2FA).
- Metas de ahorro personalizadas y manejo de varias cuentas o billeteras.
- Conexión directa con bancos.
- Exportación de reportes.
- Respaldo de fotos de recibos en Supabase Storage (la columna existe, pero la app aún no sube archivos).
- Certificate pinning y detección de dispositivos con root/jailbreak.

## Capturas de pantalla

Capturas tomadas en un celular Android. Cada sección se puede desplegar.

<details open>
<summary><b>Acceso</b></summary>

| Pantalla | Modo claro | Modo oscuro |
| --- | :---: | :---: |
| Inicio de sesión | <img src="docs/img/inicio%20de%20sesion.jpeg" alt="Inicio de sesión, modo claro" width="250"> | <img src="docs/img/inicio%20de%20sesion_modo%20oscuro.jpeg" alt="Inicio de sesión, modo oscuro" width="250"> |

Diálogo del sistema para desbloquear la app (foto del celular):

<img src="docs/img/desbloqueo(huella,pin,rostro).jpeg" alt="Desbloqueo con huella, rostro o PIN" width="250">

</details>

<details open>
<summary><b>Uso diario</b></summary>

| Pantalla | Modo claro | Modo oscuro |
| --- | :---: | :---: |
| Inicio | <img src="docs/img/inicio.jpeg" alt="Inicio, modo claro" width="250"> | <img src="docs/img/Inicio_modo_oscuro.jpeg" alt="Inicio, modo oscuro" width="250"> |
| Nuevo movimiento | <img src="docs/img/nuevo%20gasto.jpeg" alt="Nuevo movimiento, modo claro" width="250"> | <img src="docs/img/nuevo%20gasto_modo%20oscuro.jpeg" alt="Nuevo movimiento, modo oscuro" width="250"> |
| Presupuestos | <img src="docs/img/presupuesto_modo%20claro.jpeg" alt="Presupuestos, modo claro" width="250"> | <img src="docs/img/presupuesto_modo%20oscuro.jpeg" alt="Presupuestos, modo oscuro" width="250"> |
| Reportes | <img src="docs/img/reportes.jpeg" alt="Reportes, modo claro" width="250"> | <img src="docs/img/reporte_modo%20oscuro.jpeg" alt="Reportes, modo oscuro" width="250"> |
| Simulador | <img src="docs/img/simulador.jpeg" alt="Simulador, modo claro" width="250"> | <img src="docs/img/simulador_modo%20oscuro.jpeg" alt="Simulador, modo oscuro" width="250"> |

</details>

<details>
<summary><b>Perfil y cuenta</b></summary>

| Pantalla | Modo claro | Modo oscuro |
| --- | :---: | :---: |
| Perfil: cuenta y seguridad | <img src="docs/img/perfil%201_modo%20claro.jpeg" alt="Perfil: cuenta y seguridad, modo claro" width="250"> | <img src="docs/img/perfil%201_modo%20oscuro.jpeg" alt="Perfil: cuenta y seguridad, modo oscuro" width="250"> |
| Perfil: preferencias, apariencia y legal | <img src="docs/img/perfil%202_modo%20claro.jpeg" alt="Perfil: preferencias, apariencia y legal, modo claro" width="250"> | <img src="docs/img/perfil%202_modo%20oscuro.jpeg" alt="Perfil: preferencias, apariencia y legal, modo oscuro" width="250"> |
| Cambiar nombre | <img src="docs/img/cambio%20nombre_modo%20claro.jpeg" alt="Cambiar nombre, modo claro" width="250"> | <img src="docs/img/cambio%20nombre_modo%20oscuro.jpeg" alt="Cambiar nombre, modo oscuro" width="250"> |
| Cambiar contraseña | <img src="docs/img/cambio%20contrase%C3%B1a_modo%20claro.jpeg" alt="Cambiar contraseña, modo claro" width="250"> | <img src="docs/img/cambio%20de%20contrase%C3%B1a_modo%20oscuro.jpeg" alt="Cambiar contraseña, modo oscuro" width="250"> |
| Cerrar sesión | <img src="docs/img/cerrar%20sesion_modo%20claro.jpeg" alt="Cerrar sesión, modo claro" width="250"> | <img src="docs/img/cerrar%20sesion_modo%20oscuro.jpeg" alt="Cerrar sesión, modo oscuro" width="250"> |
| Eliminar cuenta | <img src="docs/img/eliminar%20cuenta_modo%20claro.jpeg" alt="Eliminar cuenta, modo claro" width="250"> | <img src="docs/img/eliminar%20cuenta_modo%20oscuro.jpeg" alt="Eliminar cuenta, modo oscuro" width="250"> |

</details>

<details>
<summary><b>Documentos legales</b></summary>

| Pantalla | Modo claro | Modo oscuro |
| --- | :---: | :---: |
| Política de tratamiento de datos | <img src="docs/img/politica%20de%20datos_modo%20claro.jpeg" alt="Política de tratamiento de datos, modo claro" width="250"> | <img src="docs/img/politica%20de%20datos_modo%20oscuro.jpeg" alt="Política de tratamiento de datos, modo oscuro" width="250"> |
| Términos de uso | <img src="docs/img/terminos%20de%20uso_modo%20claro.jpeg" alt="Términos de uso, modo claro" width="250"> | <img src="docs/img/terminos%20de%20uso_modo%20oscuro.jpeg" alt="Términos de uso, modo oscuro" width="250"> |

</details>

Faltan, entre otras, las capturas de registro, recuperación de contraseña, bienvenida, cámara y "Confirma los datos", historial y notificaciones; la lista completa está en [`docs/09-pruebas.md`](docs/09-pruebas.md) §9.8.

## Arquitectura

Clean Architecture + MVVM, organizada por funcionalidad (feature-first): la interfaz depende de la lógica de negocio, y esta no depende de Flutter, Drift ni Supabase.

```mermaid
flowchart LR
    subgraph DISP["Dispositivo"]
        UI["Views (Flutter)"] --> VM["ViewModels (Riverpod)"] --> UC["Casos de uso / dominio"]
        UC --> REPO["Repositorios"]
        REPO --> DB[("Drift / SQLite3MultipleCiphers")]
        REPO --> SYNC["Servicio de sincronización"]
        SYNC --> DB
    end
    subgraph NUBE["Supabase"]
        AUTH["Auth"]
        PG[("PostgreSQL + RLS")]
        ST[("Storage: recibos")]
    end
    REPO -- "HTTPS" --> AUTH
    SYNC -- "HTTPS" --> PG
    SYNC -- "HTTPS" --> ST
```

### Tecnologías (versiones de `pubspec.yaml`)

| Paquete | Versión | Uso |
| --- | --- | --- |
| flutter_riverpod | ^3.4.3 | Estado e inyección de dependencias |
| go_router | ^18.0.2 | Navegación |
| intl | ^0.20.3 | Formato de moneda y fechas |
| drift | ^2.35.2 | Base de datos local (SQLite) |
| sqlite3 | ^3.7.1 | Motor SQLite, con hook `sqlite3mc` (SQLite3MultipleCiphers) |
| flutter_secure_storage | ^11.2.0 | Tokens de sesión y claves de cifrado |
| supabase_flutter | ^2.18.3 | Autenticación, PostgreSQL y Storage |
| flutter_localizations | SDK | Textos del sistema en español (`es_CO`) |
| camera | 0.12.1 | Captura de la foto del recibo |
| image_picker | 1.2.4 | Selección de foto desde la galería |
| google_mlkit_text_recognition | 0.17.1 | OCR del recibo en el dispositivo |
| permission_handler | 12.0.3 | Permiso de cámara y de notificaciones |
| cryptography / cryptography_flutter | 2.9.0 / 2.3.4 | Cifrado AES-256-GCM de las imágenes de recibos |
| flutter_local_notifications | 22.3.2 | Alertas de presupuesto |
| connectivity_plus | 7.3.2 | Señal de conexión |
| local_auth | 3.0.2 | Desbloqueo con huella, rostro o PIN del celular |

Detalle completo y justificación de cada elección en [`docs/06-arquitectura.md`](docs/06-arquitectura.md) §6.1.

## Estructura de carpetas

```
lib/
├── main.dart, app.dart
├── core/
│   ├── config/         # Variables de entorno
│   ├── theme/          # AppPalette (claro y oscuro), AppSpacing, AppRadius, AppTheme, ThemeModeController
│   ├── widgets/        # Componentes reutilizables (galería en /dev/components)
│   ├── router/         # Rutas de go_router, redirect de sesión
│   ├── utils/          # CurrencyFormatter, validaciones, fechas
│   ├── security/       # Almacenamiento seguro, claves de cifrado, biometría
│   ├── database/       # Drift: tablas, migraciones, apertura cifrada
│   ├── sync/            # Sincronización, cola, señal de red
│   ├── notifications/  # Notificaciones locales de presupuesto
│   └── errors/         # Errores y mensajes para el usuario
└── features/
    ├── auth/           # Login, registro, recuperación, desbloqueo
    ├── home/           # Inicio: disponible, alertas, últimos movimientos
    ├── movements/      # Nuevo gasto/ingreso, confirmación, OCR, historial
    ├── budgets/        # Categorías, presupuestos y alertas
    ├── reports/        # Reportes por categoría y comparación mensual
    ├── simulator/       # Simulador de ahorro
    ├── onboarding/      # Bienvenida para usuarios nuevos
    └── profile/         # Perfil, seguridad, eliminación de cuenta
```

- `test/` replica la estructura de `lib/` (pruebas unitarias y de widgets).
- `supabase/` tiene las migraciones SQL del esquema remoto (`migrations/`), el script de verificación (`verify.sql`) y el de reversión en desarrollo (`rollback_5b.sql`).
- `docs/` tiene la documentación técnica completa (ver [Documentación](#documentación)).
- `env/` tiene la plantilla de variables de entorno (`dev.example.json`); `env/*.json` con claves reales está en `.gitignore`.

## Modelo de datos

Tablas del esquema remoto en Supabase (PostgreSQL): `categorias`, `movimientos`, `presupuestos`, `recibos` y `perfiles`. Bucket privado de Storage `recibos` (5 MB, JPEG/PNG, ruta `{usuario_id}/{recibo_id}.jpg`). Base local en Drift, versión 5 del esquema, con las mismas tablas de negocio más `cola_sincronizacion`, `metadatos_sync`, `ajustes_locales` y `alertas_enviadas` (sin sincronizar).

```mermaid
erDiagram
    AUTH_USERS ||--|| PERFILES : "tiene"
    PERFILES ||--o{ MOVIMIENTOS : "registra"
    PERFILES ||--o{ PRESUPUESTOS : "define"
    CATEGORIAS ||--o{ MOVIMIENTOS : "clasifica"
    CATEGORIAS ||--o{ PRESUPUESTOS : "limita"
    MOVIMIENTOS ||--o| RECIBOS : "tiene"
    CATEGORIAS {
        uuid id
        uuid usuario_id "NULL = predeterminada"
        text nombre
        text tipo
    }
    MOVIMIENTOS {
        uuid id
        uuid usuario_id
        uuid categoria_id
        text tipo
        bigint monto
        date fecha
    }
    PRESUPUESTOS {
        uuid id
        uuid usuario_id
        uuid categoria_id
        date mes
        bigint monto_limite
    }
    RECIBOS {
        uuid id
        uuid movimiento_id "único entre los no eliminados"
        uuid usuario_id
        text ruta_storage "NULL si no se respalda"
        bigint total_detectado
    }
```

Reglas de integridad principales: montos mayores que cero, borrado lógico (`eliminado_en`), un presupuesto único por usuario/categoría/mes entre los activos, un recibo único por movimiento entre los activos y categorías predeterminadas con `usuario_id` nulo. Detalle completo en [`docs/06-arquitectura.md`](docs/06-arquitectura.md) §6.4.

## Sincronización sin conexión

La interfaz siempre lee y escribe en la base local; la sincronización ocurre en segundo plano. Cada cambio se agrega a una cola local (`cola_sincronizacion`) que se envía (push, por lotes con upsert) y luego se recibe lo nuevo del servidor (pull, por el cursor `sincronizado_en`). Los identificadores se generan en el dispositivo (UUID), por lo que un reenvío nunca duplica un registro.

- **La última escritura gana**: ante un conflicto, se conserva el registro con `actualizado_en` más reciente (con empate, el de id mayor).
- **La eliminación prevalece**: si un registro se eliminó en un lugar y se modificó en otro, se respeta la eliminación.
- La misma regla se aplica también en el servidor con un trigger (migración 009), para que un celular que estuvo sin conexión no pise una edición más reciente de otro dispositivo.
- La sincronización se dispara al abrir la app, al iniciar sesión, 2 segundos después de cada escritura, al volver a primer plano, cada 5 minutos y al recuperar la red (`connectivity_plus`).

Detalle completo en [`docs/06-arquitectura.md`](docs/06-arquitectura.md) §6.6.

## Seguridad y privacidad

- **Autorización en la base de datos**: Row Level Security activado en todas las tablas de Supabase; cada usuario solo puede leer y escribir sus propios registros.
- **Base local cifrada**: SQLite3MultipleCiphers con una clave aleatoria de 256 bits, generada en el dispositivo y guardada en el almacenamiento seguro del sistema.
- **Imágenes de recibos cifradas**: AES-256-GCM con una clave propia de 32 bytes, distinta de la de la base; la imagen sin cifrar solo existe mientras corre el OCR, en una carpeta temporal que se borra apenas termina.
- **Credenciales en el almacenamiento seguro del sistema**: tokens de sesión, claves de cifrado, la marca de sesión en espera y la preferencia de bloqueo viven solo en `flutter_secure_storage` (Keystore en Android, Keychain en iOS); nunca en SharedPreferences.
- **Bloqueo opcional de la app**: con `local_auth`, el sistema decide entre huella, rostro o el PIN/patrón/contraseña del celular. No existe un PIN propio de MisLukas, ni se guarda ningún hash de PIN.
- **Borrado lógico y eliminación de cuenta**: los movimientos se marcan como eliminados (`eliminado_en`) para poder sincronizar la eliminación; eliminar la cuenta reautentica con la contraseña y llama a la función `eliminar_mi_cuenta()` (SECURITY DEFINER, sin `service_role`), que borra en cascada todos los datos del usuario.
- **Consultas siempre parametrizadas**, tanto en Drift (local) como en el cliente de Supabase (remoto); nunca se construye SQL con interpolación de texto.

**Qué NO hay todavía**: sin `FLAG_SECURE` (las capturas de pantalla siguen permitidas; se usa una capa propia en la vista de recientes), sin CAPTCHA en registro/login/recuperación, sin límite de intentos por cuenta configurado en el servidor, sin certificate pinning, sin detección de root/jailbreak, sin autenticación de dos factores.

Detalle completo, modelo de amenazas y referencia a OWASP Mobile Top 10/MASVS en [`docs/08-seguridad.md`](docs/08-seguridad.md).

## Cómo ejecutarla

**Requisitos**: Flutter (el proyecto usa el SDK de Dart `^3.13.4`), un proyecto de [Supabase](https://supabase.com) y un emulador o celular Android. El equipo desarrolla en **Windows**; iOS se compila después en un Mac.

1. Clona el repositorio y entra a la carpeta del proyecto.
2. Crea un proyecto en Supabase (plan gratuito).
3. En el **SQL Editor** del panel de Supabase, ejecuta en orden las 9 migraciones de `supabase/migrations/` (ver [Base de datos](#base-de-datos)) y luego `supabase/verify.sql` para confirmar que todo quedó bien.
4. Copia la plantilla de variables de entorno y complétala con los datos de tu proyecto:

   ```bat
   copy env\dev.example.json env\dev.json
   ```

   `env/dev.json` lleva `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` (la clave pública, nunca `service_role`). Ese archivo está en `.gitignore`.
5. Instala las dependencias:

   ```bat
   flutter pub get
   ```
6. Ejecuta la app:

   ```bat
   flutter run --dart-define-from-file=env/dev.json
   ```

**Si falla:**
- *"SUPABASE_URL no está definida" o similar*: falta crear `env/dev.json` a partir de `env/dev.example.json`, o no se pasó `--dart-define-from-file`.
- *El proyecto de Supabase no responde*: en el plan gratuito, un proyecto sin actividad se pausa. Entra al panel de Supabase y usa **"Resume project"**.

## Base de datos

Scripts SQL versionados en `supabase/migrations/`, ejecutados a mano en el SQL Editor de Supabase (sin CLI ni Docker).

| Orden | Archivo | Qué crea |
| --- | --- | --- |
| 1 | `001_funciones_comunes.sql` | Funciones de los triggers (`sincronizado_en`, `actualizado_en`, pertenencia de la categoría) |
| 2 | `002_categorias.sql` | Tabla `categorias`, las 7 predeterminadas, RLS y permisos |
| 3 | `003_movimientos.sql` | Tabla `movimientos`, RLS y permisos |
| 4 | `004_presupuestos.sql` | Tabla `presupuestos`, RLS y permisos |
| 5 | `005_recibos.sql` | Tabla `recibos`, RLS y permisos |
| 6 | `006_perfiles.sql` | Tabla `perfiles`, trigger de registro en `auth.users` y perfiles de las cuentas existentes |
| 7 | `007_storage_recibos.sql` | Bucket privado `recibos` y sus políticas |
| 8 | `008_recibos_indice_por_usuario.sql` | Cambia la unicidad de recibos a (usuario_id, movimiento_id) |
| 9 | `009_sincronizacion_y_cuenta.sql` | Última escritura gana en el servidor, política de delete en Storage y `eliminar_mi_cuenta()` |

Se ejecutan una sola vez, en orden, cada una envuelta en `begin`/`commit` y repetible. La verificación completa con `supabase/verify.sql` crea tres usuarios temporales, prueba RLS, permisos y aislamiento entre usuarios, y revierte todo al final. El archivo [`supabase/MisLukas_script_bd.sql`](supabase/MisLukas_script_bd.sql) reúne las 9 migraciones en un solo script. Guía completa en [`supabase/README.md`](supabase/README.md).

## Pruebas

```bat
flutter analyze
flutter test --concurrency=1
```

Las pruebas están en `test/`, con la misma estructura de `lib/`, y cubren el dominio (casos de uso, simulador, presupuestos y alertas), la base local con Drift, la sincronización contra un servidor falso, el parser de recibos y las pantallas (estados, textos y pruebas de widget). Última ejecución registrada en [`docs/09-pruebas.md`](docs/09-pruebas.md) §9.2: 2026-11-28, Flutter 3.47.5, **855 pruebas pasando**. `--concurrency=1` evita que el equipo se quede sin memoria en paralelo; el resultado es el mismo, solo tarda más.

## Compilar un APK de prueba

```bat
flutter build apk --dart-define-from-file=env/dev.json
```

El APK generado incluye la URL y la clave **pública** del proyecto de Supabase usado para compilarlo. Esa clave por sí sola no da acceso a los datos (Row Level Security lo impide), pero el APK no se publica en este repositorio ni en ningún lugar público sin revisar antes contra qué proyecto de Supabase apunta.

## Documentación

Documentación técnica completa en `docs/`, fuente de verdad del proyecto:

| Archivo | Contenido |
| --- | --- |
| [`01-introduccion.md`](docs/01-introduccion.md) | Qué es la app, propósito del documento, alcance del MVP |
| [`02-problema-justificacion.md`](docs/02-problema-justificacion.md) | Problema, solución, diferenciadores |
| [`03-usuarios.md`](docs/03-usuarios.md) | Público objetivo, personas, escenarios, historias de usuario |
| [`04-requisitos.md`](docs/04-requisitos.md) | Requisitos funcionales y no funcionales |
| [`05-diseno-ui.md`](docs/05-diseno-ui.md) | Flujo de navegación, pantallas, estados, guía de estilo |
| [`06-arquitectura.md`](docs/06-arquitectura.md) | Stack, capas, modelo de datos, almacenamiento, sincronización, Supabase |
| [`07-funciones-dispositivo.md`](docs/07-funciones-dispositivo.md) | Cámara, OCR, notificaciones, biometría, permisos |
| [`08-seguridad.md`](docs/08-seguridad.md) | Autenticación, RLS, inyección SQL, protección local, Ley 1581 |
| [`09-pruebas.md`](docs/09-pruebas.md) | Evidencias: verify.sql, pruebas automáticas, pruebas manuales, mediciones |

Los textos legales que muestra la app están en [`docs/legal/`](docs/legal/): [política de tratamiento de datos](docs/legal/MisLukas_Politica_v1.md) y [términos de uso](docs/legal/MisLukas_Terminos_v1.md).

## Flujo de trabajo del equipo

El historial de commits (`git log --oneline -30`) muestra una rama por fase del desarrollo (`fase-1-base`, `fase-2-componentes`, `fase-3-pantallas`, `fase-4-datos`, `fase-5-supabase`, `fase-6-dispositivo`, `fase-7-perfil` y el modo oscuro de `fase-8-modo-oscuro`), integrada a `main` mediante un *pull request* revisado en GitHub (`Merge pull request #N from Aryeisor/<rama>`). Los mensajes de commit siguen un patrón `tipo(alcance): descripción` (por ejemplo `feat(fase-6b): alertas de presupuesto con notificaciones y senal real de conexion`) o `Fase N: descripción` en las fases más tempranas, siempre en minúsculas y en español.

## Equipo y contexto académico

- **Institución**: FESC (Fundación de Estudios Superiores Comfanorte).
- **Asignatura**: Diseño Móvil, Ingeniería de Software.
- **Integrantes**: Miguel Madariaga, Cristhian Robles, Dani Carvajal.
- **Entrega**: lunes 30 de noviembre de 2026.

## Estado del proyecto y limitaciones conocidas

- Fase actual de desarrollo: **6** (funciones del dispositivo), según `CLAUDE.md`.
- **iOS**: la app compila desde el mismo código, pero queda pendiente compilarla y probarla en un Mac (no hay evidencia de pruebas en iOS en `docs/09-pruebas.md`).
- Modo oscuro: la pantalla de arranque nativa de Android sigue el modo del celular, no la preferencia elegida en la app.
- El respaldo de fotos de recibos en Supabase Storage y la eliminación de solo la foto de un recibo quedan pendientes (`docs/08-seguridad.md` §8.9.3).
- El correo que confirma la eliminación de la cuenta queda pendiente de un proveedor SMTP propio.
- La app funciona con una sola cuenta/billetera por usuario; no hay manejo de varias cuentas, saldo inicial ni saldo acumulado entre meses (ver "Fuera del MVP").
- Varias evidencias de pruebas manuales y mediciones en `docs/09-pruebas.md` están marcadas "por completar".
