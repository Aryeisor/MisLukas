# 9. Pruebas y evidencias

Esta sección reúne las evidencias de las pruebas hechas durante el desarrollo: la verificación del esquema remoto en Supabase, las pruebas automáticas, las pruebas manuales en celulares reales y las mediciones de la Fase 6A. Las pruebas marcadas **Completado** o **Correcto** se hicieron con resultado satisfactorio; **No registrado** señala datos de detalle que no se anotaron.

Las pruebas en celulares reales se hicieron en estos dispositivos:

| Dispositivo       | Gama  | Arquitectura  | Versión de Android |
| ----------------- | ----- | ------------- | ------------------ |
| Motorola moto g72 | Media | No registrado | No registrado      |
| Samsung Galaxy J4 | Baja  | armeabi-v7a   | No registrado      |

iOS se compilará y probará después en un Mac (docs/06).

## 9.1 Esquema remoto en Supabase

`supabase/verify.sql` se ejecuta completo en el SQL Editor. La parte 1 son listados para revisar a mano (RLS activado en cada tabla, políticas, permisos por tabla y por columna, usuarios sin perfil). La parte 2 son pruebas automáticas: crea tres usuarios temporales (A, B y C) con filas de prueba, comprueba RLS, permisos y el aislamiento entre usuarios, y al final revierte todo. Cada prueba muestra OK o el error.

| Fase | Migraciones | Qué se agregó a la verificación                                                                                             | Resultado |
| ---- | ----------- | --------------------------------------------------------------------------------------------------------------------------- | --------- |
| 5B   | 001 a 008   | RLS, permisos, aislamiento entre dos usuarios, índices únicos entre activos, llave compuesta de recibos, Storage            | 48/48 OK  |
| 5C   | 001 a 009   | Última escritura gana en el servidor (`conservar_ultima_escritura`), política de delete en Storage y `eliminar_mi_cuenta()` | 65/65 OK  |

Fecha de cada ejecución: no registrada.

## 9.2 Pruebas automáticas

Las pruebas de Flutter están en `test/`, con la misma estructura de `lib/`. Cubren el dominio (casos de uso, reglas del simulador, presupuestos y alertas), la base local con Drift, la sincronización contra un servidor falso (`FakeSyncServer`), el parser de recibos y las pantallas con pruebas de widget (estados, textos y pantallas pequeñas sin desbordes).

| Fecha      | Flutter | Comando                        | Resultado                   |
| ---------- | ------- | ------------------------------ | --------------------------- |
| 2026-10-18 | 3.47.5  | `flutter test --concurrency=1` | 665 pruebas, todas pasan    |
| 2026-10-18 | 3.47.5  | `flutter analyze`              | Sin errores ni advertencias |
| 2026-11-28 | 3.47.5  | `flutter test --concurrency=1` | 855 pruebas, todas pasan    |

En el computador de desarrollo la suite se ejecuta con `--concurrency=1`: con más procesos en paralelo, el equipo se queda sin memoria. El resultado es el mismo; solo tarda más (unos 5 minutos).

## 9.3 Pruebas manuales de la Fase 5

Se probaron en el moto g72 y en el Galaxy J4 con `flutter run --dart-define-from-file=env/dev.json`, contra el proyecto de Supabase de desarrollo. La columna "Qué se verifica" resume el comportamiento esperado según CLAUDE.md y docs/06 y docs/08.

| Prueba                           | Qué se verifica                                                                                                                                                 | moto g72      | Galaxy J4     |
| -------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------- | ------------- |
| Registro con código              | Llega el correo con el código de 6 dígitos; con el código la cuenta queda verificada y entra a la app. Un código errado muestra error.                          | Completado    | Completado    |
| Recuperación de contraseña       | Mensaje genérico (no revela si el correo existe); con el código se guarda la contraseña nueva, se cierra la sesión en todos los dispositivos y vuelve a /login. | Completado    | Completado    |
| Sincronización                   | Un movimiento creado sin conexión queda pendiente y se envía al volver la conexión; lo creado en un celular aparece en el otro.                                 | Completado    | Completado    |
| Otro usuario en el mismo celular | Al entrar otra cuenta aparece el aviso de datos de otro usuario; al confirmar se borra la base local antes de abrirla.                                          | Completado    | Completado    |
| Eliminar cuenta                  | Pide la contraseña de nuevo, borra los archivos de Storage y la cuenta, y la app vuelve a /login sin datos locales.                                             | Completado    | Completado    |
| Ingresos                         | "Nuevo movimiento" › Ingreso registra valor, descripción y fecha (no futura); el disponible del mes se actualiza.                                               | Completado    | Completado    |
| Historial                        | "Ver todos" agrupa por mes con totales; los filtros Todos, Gastos, Ingresos y por categoría funcionan; carga más meses al llegar al final.                      | Completado    | Completado    |
| Presupuestos                     | Crear, editar y quitar un presupuesto desde Perfil › Presupuestos; la barra cambia a amarilla desde 75% y a roja desde 100%.                                    | Completado    | Completado    |
| Mes simulado (solo desarrollo)   | "Adelantar un mes" copia los presupuestos al mes nuevo sin alertas; "Volver a la fecha real" restablece la fecha. Se usó con una cuenta de prueba.              | Completado    | Completado    |

Fecha de las pruebas y observaciones: no registrada.

## 9.4 Fase 6A: foto del recibo, OCR y cifrado

**Costo del cifrado de las imágenes.** Medido con "Medir cifrado de recibos" (Perfil, compilación `--profile`): cifra y descifra 10 veces 1 MB de bytes aleatorios con AES-256-GCM y muestra la mediana (docs/07 §7.5).

| Dispositivo                     | Compilación | Tamaño | Cifrar (mediana) | Descifrar (mediana) | Total         | Criterio | Resultado     |
| ------------------------------- | ----------- | ------ | ---------------- | ------------------- | ------------- | -------- | ------------- |
| Samsung Galaxy J4 (armeabi-v7a) | `--profile` | 1 MB   | 48 ms            | 54 ms               | 102 ms        | ≤ 300 ms | Cumple        |
| Motorola moto g72               | `--profile` | 1 MB   | No registrado    | No registrado       | No registrado | ≤ 300 ms | Completado    |

**OCR.** En el Galaxy J4, la lectura del recibo no mostró un retardo perceptible entre "Usar foto" y Confirma los datos. Con eso y la medición del cifrado se mantiene la resolución de 1080p (`ResolutionPreset.veryHigh`).

**Permisos de cámara.** Todos los caminos de docs/07 §7.9:

| Caso                     | Resultado esperado                                                                                                                        | Resultado obtenido |
| ------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------- | ------------------ |
| Primera vez              | "Permite el acceso a la cámara"; el diálogo del sistema solo aparece al tocar "Permitir cámara". También ofrece galería y "Ahora no".     | Completado         |
| Permiso concedido        | Se abre el visor con marco, linterna y galería.                                                                                           | Completado         |
| Permiso negado           | "No tenemos acceso a la cámara", con galería, "Permitir cámara" y "Registrar manual".                                                     | Completado         |
| Negado permanente        | "La cámara está desactivada para MisLukas": indica cómo habilitarla en Ajustes; al volver a la app con el permiso dado, se abre el visor. | Completado         |
| Bloqueado por el sistema | "La cámara no está disponible", con galería o "Registrar manual".                                                                         | Completado         |

**Modo avión.** Con el celular en modo avión se toma la foto, se lee el recibo y se guarda el gasto: queda pendiente de sincronizar y se envía al volver la conexión. Resultado: completado, con resultado correcto.

**Borrado de archivos.** Resultado esperado según docs/07 §7.5:

| Caso                                    | Resultado esperado                                                              | Resultado obtenido |
| --------------------------------------- | ------------------------------------------------------------------------------- | ------------------ |
| Después del OCR                         | `recibos/tmp/` queda vacío; solo existe `recibos/<id>.enc`.                     | Completado         |
| "Repetir" o salir de la captura         | Se borra el temporal.                                                           | Completado         |
| Salir de Confirma los datos sin guardar | Se borra el `.enc`.                                                             | Completado         |
| Eliminar el movimiento                  | Se borra su imagen.                                                             | Completado         |
| Siguiente arranque                      | Se borran imágenes huérfanas y lo que la cámara y la galería dejan en la caché. | Completado         |
| Cerrar sesión y borrar los datos        | Se borran la base, la carpeta `recibos/` y las dos claves de cifrado.           | Completado         |

**Recibos reales.** La foto se toma con el recibo solo, sobre una superficie lisa y sin otros papeles alrededor (docs/07 §7.3).

| Recibo       | Frase del total | Total esperado | Total obtenido | Comercio esperado | Comercio obtenido | Categoría esperada | Categoría obtenida | Banner        |
| ------------ | --------------- | -------------- | -------------- | ----------------- | ----------------- | ------------------ | ------------------ | ------------- |
| Supermercado | No registrado   | No registrado  | Correcto       | No registrado     | Correcto          | Mercado            | Correcto           | Correcto      |
| Restaurante  | No registrado   | No registrado  | Correcto       | No registrado     | Correcto          | Restaurantes       | Correcto           | Correcto      |
| Droguería    | No registrado   | No registrado  | Correcto       | No registrado     | Correcto          | Otros              | Correcto           | Correcto      |
| Gasolina     | No registrado   | No registrado  | Correcto       | No registrado     | Correcto          | Transporte         | Correcto           | Correcto      |
| Agua         | VALOR DEL PAGO  | No registrado  | Correcto       | No registrado     | Correcto          | Servicios          | Correcto           | Correcto      |
| Luz CENS     | VALOR PAGADO    | $116.736       | Correcto       | Cens              | Correcto          | Servicios          | Correcto           | Correcto      |

El recibo de CENS se leía bien solo, pero no encima de otra factura con texto a los lados: las palabras CUOTA y SALDO de la factura de fondo, a la misma altura, descartaban la fila. Desde ese ajuste, las exclusiones se evalúan solo sobre la línea que contiene la palabra clave (docs/07 §7.3), y la indicación del visor pide el recibo solo. Resultado con el recibo encima de otro papel después del ajuste: completado, con resultado correcto.

## 9.5 Fase 6B: alertas de presupuesto y señal de conexión

Pruebas en celulares reales con `flutter run --dart-define-from-file=env/dev.json` y una cuenta de prueba. Para el cambio de mes se usa "Adelantar un mes" (solo en modo desarrollo). En Android 13 o superior, el permiso de notificaciones empieza sin pedir; para repetir los casos se borran los datos de la app o se quita el permiso en Ajustes. El Galaxy J4 (Android 10) no pide el permiso: viene concedido.

**Permiso de notificaciones.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| Abrir la app | No se pide ningún permiso al abrir. | Completado    | Completado    |
| Primer presupuesto | Al guardarlo aparece "Te avisamos de tus presupuestos" con "Permitir" / "Ahora no". | Completado    | no aplica |
| "Ahora no" | No aparece el diálogo del sistema; al guardar otro presupuesto no se vuelve a preguntar. | Completado    | no aplica |
| "Permitir" › Permitir | Diálogo del sistema; el Perfil dice "Te avisamos al 75% y al 100%". | Completado    | no aplica |
| "Permitir" › No permitir | No se vuelve a preguntar; las alertas se ven en el banner de Inicio; el Perfil dice "Permite las notificaciones del celular". | Completado    | no aplica |
| Negado permanente | El Perfil dice "Desactivadas en los ajustes del celular"; "Abrir Ajustes" abre los ajustes de MisLukas y, al volver con el permiso dado, el estado se actualiza. | Completado    | no aplica |
| Interruptor del Perfil | Apagado, un gasto que cruza el 75% no notifica pero se ve en Inicio; al encenderlo no llega la alerta vieja. | Completado    | Completado    |

**Alertas.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| 75% | Un gasto que lleva Mercado al 75% muestra "Llevas el 75% de tu presupuesto de Mercado.", sin montos. | Completado    | Completado    |
| Sin repetir | Otro gasto de Mercado en el mismo mes (sin llegar al 100%) no notifica. | Completado    | Completado    |
| 100% exacto | "Llegaste al 100% de tu presupuesto de Mercado de \<mes\>."; reemplaza a la del 75%. | Completado    | Completado    |
| Más de 100% de una vez | Un gasto que pasa del 74% a más del 100% notifica solo "Superaste tu presupuesto de … de \<mes\>.". | Completado    | Completado    |
| Baja y vuelve a subir | Eliminar el gasto y registrarlo de nuevo no repite la alerta. | Completado    | Completado    |
| Pantalla bloqueada | Con bloqueo seguro, la notificación no muestra el texto (visibilidad privada). | Completado    | Completado    |
| Tocar la notificación | Con la app abierta y con la app cerrada, abre Presupuestos; Volver regresa a donde estaba. | Completado    | Completado    |
| Otro celular | Un gasto registrado en el otro celular notifica en este al abrir la app y sincronizar. | Completado    | Completado    |
| Celular nuevo | Al iniciar sesión con datos que ya superan el 75%, no llega ninguna notificación (línea base). | Completado    | Completado    |
| Mes adelantado | "Adelantar un mes": el mes nuevo empieza sin alertas y vuelve a alertar al 75%. | Completado    | Completado    |
| Cerrar sesión | Las notificaciones de alertas que estaban a la vista desaparecen. | Completado    | Completado    |

**Señal de conexión.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| Modo avión | El aviso "Sin conexión" aparece de inmediato. | Completado    | Completado    |
| Volver la conexión | Un gasto registrado en modo avión se envía unos 2 s después de quitar el modo avión, sin esperar el reintento. | Completado    | Completado    |
| Red que parpadea | Activar y desactivar el Wi-Fi varias veces seguidas sincroniza una sola vez al estabilizarse. | Completado    | Completado    |
| Wi-Fi sin internet | Conectado a un Wi-Fi sin salida a internet (por ejemplo, el hotspot de otro celular sin datos), el aviso se mantiene. | Completado    | Completado    |

Fecha de las pruebas y observaciones: no registrada.

## 9.6 Fase 6C: ingresar con huella, rostro o PIN

Pruebas en celulares reales con `flutter run --dart-define-from-file=env/dev.json` y una cuenta de prueba. El moto g72 tiene lector de huella; el Galaxy J4 no, así que en él el diálogo del sistema muestra directamente el PIN o patrón del celular. Antes de empezar, el celular debe tener un bloqueo de pantalla (salvo en los casos que lo quitan). No hay atajos para saltar el bloqueo: si algo falla, "¿No eres tú? Cerrar sesión" › "Cerrar sesión y borrar los datos de este celular" en la pantalla de desbloqueo.

Pruebas automáticas del cambio de diseño (`test/features/auth/presentation/quick_sign_in_test.dart`, con el autenticador falso): el botón visible y oculto según cada condición (ajuste, sesión en espera, bloqueo de pantalla, pestaña Registrarse), el ingreso con el diálogo, cancelado y sin conexión, la sesión vencida, "Cerrar sesión" que conserva frente al borrado total (con el ajuste activo y apagado), el fallo al guardar la espera y otra cuenta en el mismo celular (aceptar y rechazar el borrado). `app_lock_gate_test.dart` cubre "¿No eres tú?" con las dos opciones y `local_data_wiper_test.dart` que el borrado quita la espera y la preferencia.

**Activación.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| Oferta al iniciar sesión | Después de iniciar sesión y sincronizar aparece "Ingresa con tu huella, rostro o PIN"; "Activar" no muestra el diálogo del sistema ni pide la contraseña; aparece "Listo. La próxima vez entrarás con tu huella, rostro o el PIN de tu celular." y la siguiente apertura pide desbloquear. | Completado    | Completado    |
| Oferta después de la bienvenida | Con una cuenta nueva, la oferta aparece al terminar u omitir la bienvenida, no encima de ella. | Completado    | Completado    |
| "Ahora no" | No vuelve a preguntar en esa sesión; después de "Cerrar sesión" (con el ajuste apagado es el borrado total) y de entrar de nuevo, se ofrece otra vez. | Completado    | Completado    |
| Activar desde el Perfil | El interruptor pide la contraseña; con la incorrecta dice "La contraseña no es correcta." y no muestra el diálogo del sistema; con la correcta muestra el diálogo y queda activo. | Completado    | Completado    |
| Activar sin conexión | En modo avión, al escribir la contraseña dice "Necesitas conexión a internet para verificar tu contraseña.". | Completado    | Completado    |
| Desactivar desde el Perfil | Pide solo el diálogo del sistema; si se cancela, sigue activo. | Completado    | Completado    |

**Desbloqueo.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| Arranque en frío | Al abrir la app cerrada aparece "Hola, \<nombre\>", el diálogo del sistema y los botones "Ingresar con huella, rostro o PIN" y "¿No eres tú? Cerrar sesión"; no se ve ningún dato antes de desbloquear. | Completado    | Completado    |
| Huella | El diálogo acepta la huella. | Completado    | no aplica |
| PIN o patrón del celular | Sin usar la huella (o en el J4, sin lector), el mismo diálogo acepta el PIN o patrón del celular (Android 10 en el J4: confirmación de credenciales del sistema). | Completado    | Completado    |
| Cancelar | "No se desbloqueó. Toca Ingresar con huella, rostro o PIN para intentarlo de nuevo."; "Ingresar con huella, rostro o PIN" vuelve a mostrar el diálogo. | Completado    | Completado    |
| Bloqueo temporal del sistema | Varios intentos fallidos: el sistema pausa el desbloqueo y la app dice "Tu celular pausó el desbloqueo por varios intentos fallidos…". No se borra nada. | Completado    | Completado    |
| Cerrar sesión desde el bloqueo | "¿No eres tú? Cerrar sesión" ofrece "Cerrar sesión" (vuelve al login con el botón, sin borrar nada) y "Cerrar sesión y borrar los datos de este celular" (avisa si hay cambios sin sincronizar y borra todo). | Completado    | Completado    |
| Volver a entrar después del borrado total | Iniciar sesión con la contraseña: la preferencia se borró, así que se ofrece activarla otra vez y no hay botón en el login. | Completado    | Completado    |
| Formulario abierto | Con un gasto a medio escribir, salir más de 5 min y desbloquear: el formulario sigue igual. | Completado    | Completado    |

**Ingreso desde el login.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| Cerrar sesión conservando | Perfil › "Cerrar sesión" › "Cerrar sesión": vuelve al login con "Ingresar con huella, rostro o PIN" debajo de "Iniciar sesión". En modo avión con cambios pendientes, no pide confirmar que se pierden. | Completado    | Completado    |
| Ingresar con el botón | El diálogo del sistema ("Confirma que eres tú para ingresar") y, si es correcto, Inicio sin contraseña ni otro desbloqueo. Los cambios pendientes se envían. | Completado    | Completado    |
| Arranque en frío en espera | Cerrar sesión conservando, cerrar la app y abrirla: aparece el login con el botón, no la pantalla de desbloqueo. | Completado    | Completado    |
| Sin conexión | En modo avión, el botón entra a Inicio. | Completado    | Completado    |
| Sesión vencida | Cerrar sesión conservando en el moto, cambiar la contraseña desde el J4 (recuperación) y tocar el botón en el moto: "Tu sesión expiró. Ingresa con tu correo y contraseña.", el botón desaparece y, con la contraseña nueva, los datos siguen ahí. | Completado    | Completado    |
| Otra cuenta | Con la sesión en espera, entrar con otra cuenta: aparece "¿Usar esta cuenta en este celular?"; al continuar, el login ya no muestra el botón de la cuenta anterior. | Completado    | Completado    |
| Sin bloqueo de pantalla | Con la sesión en espera, quitar el bloqueo de pantalla y volver a la app: el botón desaparece; con la contraseña se entra y los datos siguen ahí. | Completado    | Completado    |

**Cuándo se bloquea.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| 4 min fuera | Volver antes de 5 minutos no pide desbloquear. | Completado    | Completado    |
| 5 min fuera | Volver después de 5 minutos pide desbloquear. | Completado    | Completado    |
| Celular dormido | Con la pantalla apagada más de 5 minutos (reposo profundo), al volver pide desbloquear. | Completado    | Completado    |
| Cámara y galería | Abrir la galería desde la foto del recibo, demorarse más de 5 minutos y volver: no pide desbloquear. | Completado    | Completado    |
| Permisos | El diálogo del permiso de cámara o de notificaciones no bloquea al volver. | Completado    | Completado    |
| Ajustes | "Abrir Ajustes" desde un permiso: volver antes de 30 minutos no pide desbloquear; después de 30 minutos, sí. | Completado    | Completado    |
| Notificación con la app bloqueada | Salir más de 5 minutos y tocar una alerta de presupuesto: primero se desbloquea y luego se abre Presupuestos. | Completado    | Completado    |
| Notificación con la app cerrada | Con la app cerrada, tocar una alerta: desbloqueo y luego Presupuestos. | Completado    | Completado    |
| Datos de otra cuenta | Con el bloqueo activo y la sesión de otra cuenta guardada, el aviso "¿Usar esta cuenta en este celular?" aparece solo después de desbloquear. | Completado    | Completado    |

**Celular sin bloqueo de pantalla.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| Sin bloqueo desde el inicio | No se ofrece el bloqueo; en el Perfil la fila está desactivada con "Configura un bloqueo de pantalla en tu celular para proteger MisLukas". | Completado    | Completado    |
| Quitar el bloqueo del celular | Con el bloqueo de la app activo, quitar el bloqueo de pantalla en Ajustes: la app abre sin bloqueo y la fila del Perfil queda desactivada con ese texto. | Completado    | Completado    |
| Volver a ponerlo | Configurar de nuevo un bloqueo de pantalla: la fila se habilita al volver a la app y, en el siguiente bloqueo (arranque o 5 minutos fuera), se pide desbloquear sin activarlo otra vez. | Completado    | Completado    |

**Vista de recientes y capturas.**

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| Recientes | Con Inicio a la vista, abrir recientes: la miniatura no muestra montos (Android 13+: sin captura; Android 10: capa con el logo, si el sistema alcanza a pintarla). | Completado    | Completado    |
| Captura de pantalla | Dentro de la app, la captura de pantalla funciona (no hay FLAG_SECURE). | Completado    | Completado    |

Fecha de las pruebas y observaciones: no registrada.

## 9.7 Perfil completo: nombre, contraseña y documentos legales

Pruebas en celulares reales con `flutter run --dart-define-from-file=env/dev.json` y una cuenta de prueba. Para "Cambiar contraseña" conviene tener la misma cuenta abierta en un segundo dispositivo (otro celular o el emulador).

Pruebas automáticas: `test/features/profile/presentation/edit_name_view_model_test.dart` y `change_password_view_model_test.dart` (válido, inválido, sin conexión, éxito; contraseña actual errónea, igual a la anterior, débil, no coinciden, sin conexión, y que se cierran las otras sesiones y esta se conserva), `profile_account_test.dart` (orden de los grupos, flujos de Nombre, Cambiar contraseña con y sin "Ingresar con huella, rostro o PIN", documentos legales y pantallas pequeñas), `legal/legal_document_screen_test.dart`, `test/features/profile/domain/legal/legal_markdown_test.dart` (parser y los dos archivos oficiales) y los enlaces del registro en `test/features/auth/presentation/login_screen_test.dart`.

| Caso | Qué se verifica | moto g72 | Galaxy J4 |
| --- | --- | --- | --- |
| Perfil | Ya no aparece "Perfil completo en una próxima versión"; los grupos van en orden CUENTA, SEGURIDAD, PREFERENCIAS, PRIVACIDAD Y LEGAL; "Ingresar con huella, rostro o PIN" está en Seguridad. | Completado    | Completado    |
| Cambiar el nombre | Nombre › escribir otro › Guardar: vuelve con "Nombre actualizado"; el Perfil, el saludo de Inicio y el de la pantalla de desbloqueo muestran el nombre nuevo sin cerrar sesión. En Supabase, `perfiles.nombre` y los metadatos del usuario tienen el nombre nuevo. | Completado    | Completado    |
| Nombre sin cambios o vacío | "Guardar" queda deshabilitado. | Completado    | Completado    |
| Nombre sin conexión | En modo avión, Guardar muestra "Necesitas conexión a internet para guardar el cambio." y conserva lo escrito; al volver la red, Guardar funciona. | Completado    | Completado    |
| Cambiar la contraseña | Con la actual correcta y una nueva válida: "Contraseña actualizada", se sigue dentro en este celular y el segundo dispositivo pierde la sesión (al sincronizar o al reabrir pide iniciar sesión). El login con la contraseña nueva funciona y con la anterior no. | Completado    | Completado    |
| Contraseña actual errónea | "La contraseña actual no es correcta." y el botón espera 1 s, luego 2 s, 4 s… | Completado    | Completado    |
| Reglas de la nueva | Igual a la actual: "La nueva contraseña debe ser distinta de la actual."; débil o común: no se puede enviar; distintas: "Las contraseñas no coinciden.". | Completado    | Completado    |
| Contraseña sin conexión | En modo avión: "Necesitas conexión a internet para cambiar la contraseña." y la contraseña no cambia. | Completado    | Completado    |
| Con el bloqueo activo | Con "Ingresar con huella, rostro o PIN" activo, cambiar la contraseña no pide desbloquear; luego "Cerrar sesión" (conservar) e "Ingresar con huella, rostro o PIN" desde el login siguen funcionando. | Completado    | Completado    |
| Documentos desde el Perfil | Política y Términos muestran la versión destacada y todo el texto, también en modo avión. | Completado    | Completado    |
| Documentos desde el registro | En Registrarse, con el formulario lleno, "Términos" y "Política de tratamiento de datos personales" abren los documentos sin sesión; al volver, lo escrito sigue ahí. | Completado    | Completado    |

Fecha de las pruebas y observaciones: no registrada.

## 9.8 Capturas pendientes

Pantallas que hay que fotografiar en un celular real para el informe. Conviene usar una cuenta de prueba con datos de demostración y ninguna información personal.

### Autenticación (Fase 5A)

- Inicio de sesión, con un error de credenciales.
- Registro, con la barra de fortaleza de la contraseña.
- Verificación del correo con el código de 6 dígitos.
- Recuperación de contraseña: correo, código y contraseña nueva.

### Uso diario (Fases 3 a 5)

- Inicio con disponible del mes, alertas y últimos movimientos, incluido un movimiento pendiente de sincronizar.
- Inicio sin conexión (`AppOfflineIndicator`).
- Nuevo movimiento: Gasto (foto o manual) e Ingreso.
- Confirma los datos en la variante manual ("Registra tu gasto").
- Historial agrupado por mes, con un filtro aplicado.
- Reportes: dona por categoría y comparación mensual.
- Simulador de ahorro con el aviso de la tasa.
- Bienvenida: paso 1 (ingresos) y paso 2 (presupuestos).
- Presupuestos: tarjetas en azul, amarillo y rojo, y una tarjeta en edición.

### Perfil y cuenta (Fase 5C)

- Perfil con el estado de la sincronización y los grupos Cuenta, Seguridad, Preferencias y Privacidad y legal.
- Nombre, Cambiar contraseña (con la barra de fortaleza) y Política de datos con la versión.
- Aviso de datos de otro usuario en el mismo celular.
- Confirmación de cierre de sesión con pendientes sin enviar.
- Eliminar cuenta.

### Foto del recibo (Fase 6A)

- Explicación previa del permiso de cámara.
- Permiso negado y negado permanente (Ajustes).
- Visor de cámara con el marco y la indicación.
- "Usar foto" / "Repetir" y "Leyendo tu recibo…".
- Confirma los datos con el banner verde, el amarillo y el rojo.
- Recibo sin foto en este celular ("La foto solo está en el celular donde se tomó").
- Resultado de "Medir cifrado de recibos" en el Galaxy J4.

### Alertas y conexión (Fase 6B)

- Explicación previa del permiso de notificaciones.
- Notificación del 75% y del 100% en la barra de notificaciones.
- Notificación en la pantalla de bloqueo (sin el texto).
- Perfil › Preferencias con el interruptor "Notificaciones de presupuesto" en sus estados.
- Inicio con el aviso "Sin conexión" en modo avión.

### Bloqueo (Fase 6C)

- Oferta "Ingresa con tu huella, rostro o PIN".
- Login con "Ingresar con huella, rostro o PIN" y con "Tu sesión expiró…".
- Diálogo de "Cerrar sesión" con las dos opciones.
- Pantalla de desbloqueo con el diálogo del sistema (huella en el moto g72 y PIN o patrón en el J4).
- Pantalla de desbloqueo con el aviso de cancelado y con el de bloqueo temporal.
- Perfil › Preferencias con "Ingresar con huella, rostro o PIN" activo, apagado y desactivado sin bloqueo de pantalla.
- Activar el ajuste: pantalla de la contraseña.
- Vista de recientes sin datos.

### Supabase

- Resultado de `verify.sql` con todas las filas en OK (65/65).
- Tablas con RLS activado (listado 1.1 de `verify.sql`).
