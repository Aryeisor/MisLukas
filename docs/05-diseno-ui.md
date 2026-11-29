# 5. Diseño de la interfaz (UX/UI)

Esta sección describe cómo se ve y cómo se recorre MisLukas. Primero presentamos el flujo de navegación completo; luego cada pantalla con su objetivo, sus elementos y las acciones disponibles; después los estados que puede tener la interfaz, la guía de estilo, los principios de diseño móvil aplicados y el estado actual de los bocetos.

Los bocetos se construyeron en Figma a partir de un sistema visual común, de modo que todas las pantallas compartan colores, tipografía, componentes y comportamiento. La idea detrás del diseño es que la aplicación se sienta tranquila y ordenada: el dinero ya genera suficiente ansiedad como para que la interfaz sume ruido.

## 5.1 Flujo de navegación

La navegación de MisLukas se organiza en tres bloques: el acceso, que decide si el usuario debe iniciar sesión o solo desbloquear la app; la navegación principal, con una barra inferior de cuatro pestañas; y el flujo de registro de un movimiento (gasto o ingreso), que se abre desde la pantalla de inicio y regresa a ella al terminar. Un usuario nuevo ve además, una sola vez, la bienvenida.

**Decisión al abrir la aplicación.** Cada vez que el usuario abre MisLukas, la aplicación revisa si existe una sesión guardada en el almacenamiento seguro del dispositivo:

- **Si no hay sesión**, muestra la pantalla de inicio de sesión y registro.
- **Si hay sesión** y el usuario activó el bloqueo, muestra la pantalla de desbloqueo y el diálogo del bloqueo del celular (huella, rostro o el PIN, patrón o contraseña del sistema). Solo después de desbloquear se muestra información financiera.

Esta decisión evita dos problemas opuestos: pedir la contraseña cada vez, lo que haría la app incómoda, y abrirla directamente, lo que expondría los datos a cualquiera que tome el celular.

**Navegación principal.** Una vez dentro, la barra inferior da acceso directo a las cuatro secciones de la aplicación: Inicio, Reportes, Simular y Perfil. Se eligió una barra inferior y no un menú lateral porque las cuatro secciones son de uso frecuente y deben estar siempre a un toque y al alcance del pulgar.

**Flujo de nuevo movimiento.** Desde Inicio, el botón "Nuevo movimiento" abre una pantalla con el selector Gasto | Ingreso. Con Gasto, el usuario elige el método de registro; ambos métodos terminan en la pantalla de confirmación. Con Ingreso, escribe el valor, la descripción y la fecha en la misma pantalla. Al guardar, regresa a Inicio con un mensaje de confirmación.

**Historial y presupuestos.** Desde Inicio, "Ver todos" abre el historial de movimientos; tocar un movimiento abre su edición. Desde Perfil, en Preferencias, "Presupuestos" abre los presupuestos del mes. Las dos pantallas se abren encima de la navegación principal y vuelven a donde estaba el usuario.

**Bienvenida.** La primera vez que entra un usuario sin ningún dato propio, después de la primera sincronización exitosa, se abre la bienvenida encima de Inicio. Al terminarla u omitirla, vuelve a donde estaba.

**Diagrama de flujo.** El siguiente código genera el diagrama en Mermaid. Se puede renderizar en mermaid.live o en FigJam y exportar como imagen para el documento.

```mermaid
flowchart TD
    A(["Abrir MisLukas"]) --> B{"¿Hay sesión guardada?"}
    B -- "No" --> C["Inicio de sesión / Registro"]
    B -- "Sí" --> D["Desbloqueo con el bloqueo del celular"]
    B -- "Sí, en espera (cerró sesión con el ajuste activo)" --> C
    C -- "Registrarse" --> C2["Verifica tu correo"]
    C2 --> C
    C -- "¿Olvidaste tu contraseña?" --> R1["Recuperar: ingresar correo"]
    R1 --> R2["Recuperar: ingresar código"]
    R2 --> R3["Recuperar: nueva contraseña"]
    R3 --> C
    C -- "Iniciar sesión" --> E["Inicio"]
    C -- "Ingresar con huella, rostro o PIN" --> E
    D -- "Desbloqueo correcto" --> E
    D -- "¿No eres tú? Cerrar sesión" --> C
    E -. "Usuario nuevo, después de sincronizar" .-> W1["Bienvenida: ingresos del mes"]
    W1 -- "Continuar u Omitir" --> W2["Bienvenida: presupuestos"]
    W2 -- "Guardar u Omitir" --> E
    E -- "Ver todos" --> HI["Historial"]
    HI -- "Tocar un movimiento" --> ED["Editar movimiento"]
    ED -- "Guardar o eliminar" --> HI
    E -- "Nuevo movimiento" --> F0{"Gasto | Ingreso"}
    F0 -- "Gasto" --> F["Nuevo gasto: elegir método"]
    F0 -- "Ingreso" --> F2["Nuevo ingreso: valor, descripción y fecha"]
    F2 -- "Guardar ingreso" --> E
    F -- "Foto del recibo" --> G["Cámara / galería"]
    G --> H["Confirma los datos"]
    F -- "Registro manual" --> H2["Registra tu gasto"]
    H -- "Guardar gasto" --> E
    H2 -- "Guardar gasto" --> E
    E --- N{{"Barra de navegación inferior"}}
    N --> I["Reportes"]
    N --> J["Simulador"]
    N --> K["Perfil"]
    I --> N
    J --> N
    K -- "Cerrar sesión" --> C
    K -- "Presupuestos" --> PR["Presupuestos del mes"]
    PR --> K
```

![Figura 5.1. Flujo de navegación](img/fig-5-1-flujo-navegacion.png)

Flujo de navegación de MisLukas.

## 5.2 Descripción de pantallas

Para cada pantalla se describe su objetivo, los elementos que la componen y las acciones que puede realizar el usuario. Las pantallas del bloque A que aún no tienen boceto se documentan como especificación de diseño, para que su construcción en Figma siga los mismos criterios.

**A. Autenticación**

**Pantalla 1. Inicio de sesión**

![fig-5-2-inicio-sesion](img/fig-5-2-inicio-sesion.png)

_Figura 5.2. Captura de la pantalla de inicio de sesión_

**Objetivo.** Permitir que un usuario registrado acceda a su cuenta de forma rápida y segura.

**Elementos.**

- Identidad de la aplicación en la parte superior: ícono de moneda en un recuadro azul claro, el nombre "MisLukas" y el lema "Controla tus lukas en un solo lugar".
- Selector de dos pestañas, "Iniciar sesión" y "Registrarse", que permite cambiar entre ambos formularios sin salir de la pantalla. La pestaña activa se resalta con fondo blanco.
- Campo **CORREO ELECTRÓNICO** con el texto de ejemplo "[tucorreo@ejemplo.com](mailto:tucorreo@ejemplo.com)".
- Campo **CONTRASEÑA** con un ícono de ojo para mostrar u ocultar lo escrito.
- Enlace "¿Olvidaste tu contraseña?" en azul, ubicado a la altura de la etiqueta del campo de contraseña, justo donde el usuario lo busca cuando no la recuerda.
- Botón principal "Iniciar sesión" en color oscuro y de ancho completo.
- Debajo de "Iniciar sesión", la sección de otras formas de entrar: un separador "o" y, uno debajo del otro, sus botones secundarios. En el MVP tiene uno solo, **"Ingresar con huella, rostro o PIN"** (ícono de huella), que aparece solo si el ajuste del mismo nombre está activo en este celular, hay una sesión guardada en espera y el celular tiene bloqueo de pantalla. Al tocarlo se abre el diálogo del sistema y, si es correcto, se entra a Inicio sin contraseña. "Continuar con Google" y "Continuar con Apple" se agregarán después en esta misma sección. Sin opciones, la sección no ocupa espacio.
- Avisos de esa sección: "Tu sesión expiró. Ingresa con tu correo y contraseña." si el servidor rechazó la sesión guardada (el botón desaparece), y los mismos del desbloqueo si el usuario cancela o el sistema pausó los intentos.

**Acciones.**

- Iniciar sesión con correo y contraseña.
- Volver a entrar con el bloqueo del celular, si la sesión quedó guardada.
- Mostrar u ocultar la contraseña.
- Ir al formulario de registro o al flujo de recuperación de contraseña.

**Decisiones de diseño.** Unir el inicio de sesión y el registro en una sola pantalla con pestañas reduce la navegación y deja claro que son dos caminos para el mismo destino. Los botones de Google y Apple se incluyen desde ahora, aunque deshabilitados, para reservar su espacio y que la incorporación futura no obligue a rediseñar la pantalla. Ante credenciales incorrectas, la pantalla muestra un mensaje genérico, sin indicar si el error está en el correo o en la contraseña; tras varios intentos fallidos, muestra un aviso de bloqueo temporal (sección 8.2).

**Pantalla 2. Registro**

![fig-5-3-registro](img/fig-5-3-registro.png)

_Figura 5.3. Captura de la pantalla de registro_

**Objetivo.** Permitir que un usuario nuevo cree su cuenta entregando solo los datos necesarios y aceptando de forma explícita el tratamiento de sus datos.

**Elementos.**

- Mismo encabezado y selector de pestañas de la pantalla anterior, con "Registrarse" activo.
- Campos **NOMBRE**, **CORREO ELECTRÓNICO**, **CONTRASEÑA** y **CONFIRMAR CONTRASEÑA**, estos dos últimos con opción de mostrar u ocultar.
- Indicador de fortaleza de la contraseña (débil, media o fuerte) y lista de requisitos que se marcan en verde al cumplirse. Aparece cuando el usuario empieza a escribir.
- Casilla de aceptación: "Acepto los Términos y la Política de tratamiento de datos personales (Ley 1581 de 2012)", con los documentos enlazados.
- Botón "Crear cuenta", que permanece en gris y deshabilitado hasta que todos los campos son válidos y la casilla está marcada.

**Acciones.**

- Completar el formulario y crear la cuenta.
- Consultar los términos y la política de datos.
- Volver a la pestaña de inicio de sesión.

**Decisiones de diseño.** El botón deshabilitado evita que el usuario envíe un formulario incompleto y descubra los errores después; el sistema le indica desde el principio qué falta. El formulario pide solo cuatro campos: el nombre se usa para personalizar el saludo y el correo para la autenticación y la recuperación. No se solicitan datos como teléfono, documento o fecha de nacimiento porque la aplicación no los necesita, lo que responde al principio de minimización de datos (sección 8.9).

**Pantalla 3. Recuperar contraseña _(por diseñar)_**

**Objetivo.** Permitir que el usuario recupere el acceso a su cuenta sin exponer información sobre qué correos están registrados.

**Especificación.** Un flujo de tres pasos con un indicador de progreso ("Paso 1 de 3") en la parte superior:

1. **Correo:** campo de correo y botón "Enviar código". Al enviar, se muestra siempre el mismo mensaje: "Si el correo está registrado, te enviaremos un código de verificación".
2. **Código:** seis casillas para los dígitos del código, texto con el tiempo de validez, enlace "Reenviar código" con un contador de espera y botón "Verificar".
3. **Nueva contraseña:** campos de nueva contraseña y confirmación, con el mismo indicador de fortaleza del registro, y botón "Guardar contraseña".

Al terminar, una pantalla de confirmación informa que la contraseña se actualizó y que por seguridad se cerró la sesión en los demás dispositivos, con un botón para volver a iniciar sesión.

**Decisiones de diseño.** Dividir el proceso en pasos cortos reduce la carga para el usuario y permite validar cada dato antes de avanzar. El mensaje idéntico en el primer paso evita que alguien use esta pantalla para averiguar si un correo tiene cuenta en MisLukas.

**Pantalla 4. Desbloqueo _(por diseñar)_**

**Objetivo.** Proteger la información cuando el usuario ya tiene sesión iniciada, sin obligarlo a escribir la contraseña cada vez.

**Especificación.**

- Saludo personalizado ("Hola, Camila") y el texto "Desbloquea para ver tus finanzas".
- Ícono de candado en un círculo azul claro.
- Botón principal "Ingresar con huella, rostro o PIN", que vuelve a abrir el diálogo de desbloqueo del sistema. El diálogo se abre solo al llegar a la pantalla.
- Botón secundario "¿No eres tú? Cerrar sesión", la salida si el usuario no puede desbloquear o no es el dueño de la cuenta. Abre el mismo diálogo del Perfil: "Cerrar sesión" vuelve al inicio de sesión conservando la sesión y los datos, y "Cerrar sesión y borrar los datos de este celular" hace el borrado total.
- Avisos: "No se desbloqueó. Toca Ingresar con huella, rostro o PIN para intentarlo de nuevo." si el usuario cancela, y "Tu celular pausó el desbloqueo por varios intentos fallidos…" si el sistema lo bloqueó por intentos.

**Decisiones de diseño.** La pantalla no muestra ningún dato financiero hasta que el desbloqueo es exitoso. No hay un PIN propio de la app (Fase 6C): el sistema muestra en el mismo diálogo la huella o el rostro si están configurados y, si no, o si fallan, el PIN, patrón o contraseña del celular. Así el usuario no tiene otra clave que recordar, la app no guarda ningún PIN y el control de intentos lo hace el sistema operativo. Todos los textos del bloqueo usan la misma forma: "huella, rostro o PIN".

**B. Principales**

**Pantalla 5. Inicio**

![fig-5-4-inicio](img/fig-5-4-inicio.png)

_Figura 5.4. Captura de la pantalla de inicio_

**Objetivo.** Responder de un vistazo a la pregunta "¿cuánto me queda este mes?" y dar acceso inmediato al registro de un gasto.

**Elementos.**

- **Encabezado** con el mes actual, el saludo "Hola, Camila" y el botón de modo (luna en modo claro, sol en modo oscuro; "Cambiar a modo oscuro/claro"). Reemplaza a la campana de notificaciones del boceto, que no tenía acción: las alertas llegan como notificaciones del sistema (docs/07 §7.4). La primera vez que se toca cambia el modo y pregunta "¿Usar el modo X solo en esta sesión o como predeterminado?" ("Solo esta sesión" / "Siempre"); con la preferencia guardada solo alterna.
- **Tarjeta principal** en azul con el texto "Disponible este mes" y el monto \$1.874.320 en tamaño grande. Debajo, los dos valores que lo componen: ingresos por \$4.250.000 con una flecha hacia arriba y gastos por \$2.375.680 con una flecha hacia abajo.
- **Alerta de presupuesto** en amarillo con un ícono de advertencia: "Presupuesto de mercado al 78%. Te quedan \$253.000 para fin de mes".
- **Sección "Últimos movimientos"** con el enlace "Ver todos". Cada movimiento se muestra en una tarjeta con el ícono de su categoría sobre un fondo de color, el nombre del comercio o concepto, la categoría y la fecha en gris, y el monto a la derecha: negro con signo menos para los gastos y verde con signo más para los ingresos.
- **Botón "+ Nuevo movimiento"** de ancho completo, ubicado sobre la barra de navegación. El boceto dice "Nuevo gasto"; se cambió para que el registro de ingresos (pantalla 6) no quede escondido detrás de un botón de gastos.
- **Barra de navegación inferior** con Inicio activo.

**Acciones.**

- Registrar un nuevo gasto o ingreso.
- Ver el historial completo de movimientos.
- Tocar un movimiento para ver su detalle, editarlo o eliminarlo.
- Navegar a las demás secciones.

**Decisiones de diseño.** La pantalla sigue un orden de lectura de lo general a lo particular: primero el disponible, luego lo que requiere atención (la alerta) y por último el detalle (los movimientos). Mostrar los ingresos y los gastos junto al disponible le permite al usuario entender de dónde sale esa cifra sin tener que calcularla. El botón de nuevo gasto se ubica en la zona inferior, la más fácil de alcanzar con el pulgar, porque es la acción que más se repite en la aplicación.

**Pantalla 6. Nuevo movimiento**

![fig-5-5-nuevo-gasto](img/fig-5-5-nuevo-gasto.png)

_Figura 5.5. Captura de la pantalla de nuevo gasto_

**Objetivo.** Permitir que el usuario elija si registra un gasto o un ingreso y, para un gasto, cómo registrarlo, guiándolo hacia el método más rápido.

**Elementos.**

- Encabezado "Nuevo gasto" con la pregunta "¿Cómo quieres registrarlo?" y un botón para cerrar. Con Ingreso, el encabezado cambia a "Nuevo ingreso" y la pregunta a "¿Cuánto dinero recibiste?".
- **Selector Gasto | Ingreso** debajo del encabezado, con el mismo componente de las pestañas de inicio de sesión (la opción activa con fondo blanco). Gasto viene seleccionado. Cada opción mide al menos 48 dp de alto y el lector de pantalla anuncia "Tipo de movimiento", el nombre de la opción y si está seleccionada.
- Tarjeta **"Foto del recibo"** con ícono de cámara, etiqueta "Recomendado" y la descripción "La app extrae el valor y sugiere la categoría automáticamente". Aparece seleccionada por defecto, con borde azul y fondo azul muy claro.
- Tarjeta **"Registro manual"** con ícono de lápiz y la descripción "Escribe el valor y elige la categoría tú mismo".
- Indicador de selección tipo radio a la derecha de cada tarjeta.
- Botón "Continuar" en la parte inferior.

**Variante Ingreso.** Al elegir Ingreso desaparecen las tarjetas de método (un ingreso no tiene recibo) y aparece el formulario en la misma pantalla:

- Campo **VALOR DEL INGRESO**, el mismo campo grande de montos del gasto.
- Campo **DESCRIPCIÓN** con el ejemplo "Ej: Salario, Prima, Freelance". Si queda vacío, el ingreso se llama "Ingreso".
- **FECHA**: un botón con el día elegido ("Hoy, 17 de octubre") que abre el calendario del sistema, en español, hasta el día de hoy. No se pueden elegir fechas futuras, igual que en un gasto.
- Botón "Guardar ingreso", deshabilitado hasta que el valor sea mayor que cero.

No hay selección de categoría: el ingreso usa siempre la categoría Ingreso. Al guardar, se vuelve a Inicio con el mensaje "Ingreso guardado", y el ingreso aparece en verde y con signo más.

**Acciones.**

- Elegir Gasto o Ingreso.
- Seleccionar un método y continuar (gasto), o completar y guardar el ingreso.
- Cerrar la pantalla y volver a Inicio.

**Decisiones de diseño.** La foto del recibo viene seleccionada por defecto porque es el método que queremos promover: es el que reduce la fricción del registro, que es el problema central que la aplicación busca resolver. Aun así, el usuario tiene el control y puede cambiar de opción con un toque. Cada opción incluye una descripción breve para que quien use la aplicación por primera vez sepa qué esperar de cada método.

**Pantalla 7. Confirma los datos**

![fig-5-6-confirma-datos-recibo](img/fig-5-6-confirma-datos-recibo.png)

_Figura 5.6. Captura de la pantalla de confirmación con recibo_

![fig-5-7-confirma-datos-manual](img/fig-5-7-confirma-datos-manual.png)
_Figura 5.7. Captura de la variante de registro manual_

**Objetivo.** Mostrar lo que la aplicación detectó en el recibo y permitir que el usuario lo revise, lo corrija si es necesario y guarde el gasto.

**Elementos (variante con recibo).**

- Encabezado con flecha para volver y el título "Confirma los datos".
- Banner verde con un ícono de verificación: "Recibo leído correctamente. Revisa y ajusta si necesitas".
- Vista previa del recibo sobre fondo oscuro, con el nombre del comercio, el NIT, los productos con sus precios y la línea del total resaltada en azul con la etiqueta "Área detectada".
- Campo **VALOR DETECTADO** con el monto (\$ 87.400) en tamaño grande y editable.
- **CATEGORÍA SUGERIDA** con chips seleccionables: Mercado, Transporte, Ocio, Servicios y Restaurantes. La categoría sugerida aparece marcada.
- **FECHA**: el mismo botón del ingreso, con el día elegido ("Hoy, 17 de octubre"), que abre el calendario del sistema hasta el día de hoy. Por defecto es hoy; no se pueden elegir fechas futuras. El gasto cuenta en el mes de esta fecha (disponible, reportes, alertas y simulador), no en el mes en que se registró.
- Campo **NOTA (OPCIONAL)**.
- Botón "Guardar gasto" con un ícono de documento.

**Implementación con la foto real (Fase 6A).** La pantalla se llena con lo que leyó el OCR (docs/07 §7.3) y difiere del boceto en tres puntos:

- **Vista previa.** Muestra la foto del recibo, descifrada en memoria, sobre el fondo oscuro, con un recuadro azul y la etiqueta "Área detectada" sobre la fila del total. Ya no muestra el NIT ni los productos: la app descarta ese texto (docs/08 §8.9.3). Si el recibo no tiene foto en este celular, muestra "La foto solo está en el celular donde se tomó"; si no se puede descifrar, "No pudimos mostrar la foto del recibo".
- **Banner según la lectura.** Verde "Recibo leído correctamente" si se encontró el total; amarillo "No encontramos el total. Escribe el valor del gasto." si se leyó el recibo, pero no el total; rojo "No pudimos leer el recibo. Puedes ingresar el valor manualmente." si no se leyó nada. Sin total, el campo se llama VALOR DEL GASTO y aparece vacío; sin categoría sugerida, la sección se llama CATEGORÍA y no trae ninguna marcada.
- **Campo COMERCIO**, debajo del valor, precargado con el comercio detectado y editable. Se guarda como descripción del movimiento; vacío, se usa el nombre de la categoría. El boceto no lo tiene, pero sin él el usuario no podría corregir el comercio.

Antes de esta pantalla está la captura: el visor de cámara con el marco, la linterna y el acceso a la galería, la revisión de la foto ("Usar foto" / "Repetir") y "Leyendo tu recibo…" mientras corre el OCR. Si no hay permiso de cámara, la captura muestra la explicación previa o cómo habilitarlo, con la galería y el registro manual como alternativas (docs/07 §7.9).

**Variante de registro manual.** Conserva la misma estructura, pero sin el banner ni la vista previa del recibo. El campo cambia a **VALOR DEL GASTO** y aparece vacío, listo para escribir. La fecha también está, con hoy por defecto.

**Edición de un gasto.** Se abre "Editar movimiento" con el valor, la categoría, la fecha y la nota del gasto, y los botones "Guardar cambios" y "Eliminar movimiento". Cambiar la fecha pasa el gasto al mes de la nueva fecha.

**Edición de un ingreso.** Al tocar un ingreso en Inicio se abre "Editar movimiento" con el formulario del ingreso (valor, descripción y fecha), sin categorías ni nota, porque el tipo no cambia al editar. Los botones "Guardar cambios" y "Eliminar movimiento" funcionan igual que en un gasto.

**Acciones.**

- Editar el valor.
- Cambiar la categoría.
- Agregar una nota.
- Cambiar la fecha.
- Guardar el gasto o volver a la pantalla anterior.

**Decisiones de diseño.** Mostrar la imagen del recibo con el área detectada resaltada le permite al usuario verificar de dónde salió el valor y confiar en el resultado. Esa transparencia es importante: si la aplicación se equivoca y el usuario no puede ver por qué, deja de confiar en la función. El valor se muestra grande y editable porque es el dato más importante y el que con más probabilidad necesita corrección. Usar una sola pantalla para ambas variantes mantiene la consistencia y simplifica el desarrollo.

**Pantalla 8. Reportes**

![fig-5-8-reportes](img/fig-5-8-reportes.png)

_Figura 5.8. Captura de la pantalla de reportes_

**Objetivo.** Mostrar en qué se fue el dinero del mes y cómo se compara con el mes anterior.

**Elementos.**

- Encabezado con el mes ("septiembre 2026"), el título "Tus gastos de septiembre" y el total del mes, \$2.375.680, en tamaño grande.
- Tarjeta **"Por categoría"** con un gráfico de dona que muestra en el centro el texto "Total · Sep 2026", acompañado de una leyenda con el color, el nombre y el porcentaje de cada categoría: Mercado 38%, Transporte 18%, Ocio 22%, Servicios 13% y Otros 9%.
- Tarjeta **"Vs. agosto 2026"** con una fila por categoría: el nombre con su color, una barra horizontal proporcional a la variación y el porcentaje de cambio. Los aumentos se muestran en rojo (Mercado +12%, Ocio +31%, Otros +5%) y las reducciones en verde (Transporte −8%, Servicios −4%). Una leyenda al final explica el significado de cada color.
- Barra de navegación con Reportes activo.

**Acciones.**

- Consultar la distribución y la variación de los gastos.
- Tocar una categoría para ver sus movimientos.
- Navegar a las demás secciones.

**Decisiones de diseño.** El gráfico de dona funciona bien para mostrar partes de un todo cuando son pocas categorías; con más de seis o siete se vuelve difícil de leer, por lo que las menos frecuentes se agrupan en "Otros". Las barras de comparación usan el rojo para los aumentos porque, en un contexto de gastos, gastar más es una señal de alerta. Además del color, cada fila muestra el signo y el porcentaje, para que la información no dependa solo del color y sea accesible para personas con dificultades para distinguirlos.

**Pantalla 9. Simulador de ahorro**

![fig-5-9-simulador-superior](img/fig-5-9-simulador-superior.png)

_Figura 5.9. Captura de la parte superior del simulador._

![fig-5-10-simulador-inferior](img/fig-5-10-simulador-inferior.png)
_Figura 5.10. Captura de la parte inferior del simulador._

**Objetivo.** Mostrar cuánto podría acumular el usuario si mantiene su ritmo de ahorro actual, y cuánto más si lo aumenta.

**Elementos.**

- Título "Simulador de ahorro" y el subtítulo "Basado en tu ritmo real de los últimos 3 meses".
- **Tarjeta azul** con el ahorro promedio: "\$420.000 / mes", calculado entre julio y septiembre de 2026.
- **Horizonte de tiempo:** control deslizante de 1 a 10 años, con el valor seleccionado (3 años) destacado en azul.
- **Aporte mensual:** el valor actual (\$420.000) con botones de menos y más para ajustarlo en pasos de \$50.000.
- **Dos tarjetas de resultado:**
  - "Sin interés": \$15.120.000, ahorro simple.
  - "Con interés", con fondo verde claro: \$16.716.595 al 7% efectivo anual estimado, con la ganancia destacada en verde: "+\$1.596.595 en intereses".
- **Gráfico "Proyección año a año"** con barras que comparan, para cada año, el ahorro sin interés (gris) y con interés (azul).
- **Sugerencia en amarillo** con un ícono de bombillo: "¿Y si ahorras \$50.000 más al mes? Llegarías a \$18.706.666 en 3 años con interés, \$1.990.071 más".
- Nota final: "Simulación estimada con tasa del 7% EA. No constituye asesoría financiera".
- Barra de navegación con Simular activo.

**Acciones.**

- Ajustar el horizonte de tiempo.
- Aumentar o disminuir el aporte mensual.
- Observar cómo se recalculan los resultados y el gráfico en tiempo real.

**Decisiones de diseño.** El simulador parte del ahorro real del usuario y no de una cifra que él mismo invente, lo que hace que la proyección sea creíble y personal. Los cálculos se actualizan en tiempo real al mover cualquier control, porque la intención es que el usuario explore y descubra por sí mismo el efecto de sus decisiones. Mostrar las cifras completas y no abreviadas (como "16,7M") evita malentendidos y hace más tangible el resultado. La sugerencia de ahorrar \$50.000 más plantea un cambio pequeño y alcanzable, y el aviso final deja claro que se trata de una estimación, no de una recomendación de inversión.

**Pantalla 10. Perfil**

**Objetivo.** Concentrar la configuración de la cuenta, la seguridad y la privacidad.

**Especificación** (boceto en `docs/img/Perfil_Boceto.png`), de arriba abajo:

- Título "Perfil".
- **Cabecera** con un avatar con las iniciales del usuario, su nombre y su correo. El nombre se edita desde el grupo Cuenta, no desde la cabecera.
- **Tarjeta de estado de sincronización**, por ejemplo "Datos sincronizados hace 5 min" o "Sin conexión, 3 cambios pendientes".
- **Grupos de opciones**, cada uno con su título en mayúsculas:
  - CUENTA: "Nombre" (muestra el nombre actual y abre la pantalla 10a) y "Cambiar contraseña" (pantalla 10b).
  - SEGURIDAD: "Ingresar con huella, rostro o PIN" (bloqueo al reabrir la app e ingreso desde el inicio de sesión).
  - PREFERENCIAS: "Presupuestos", que abre la pantalla 13, "Notificaciones de presupuesto" y "Apariencia" (Automático, Claro u Oscuro; siempre guarda).
  - PRIVACIDAD Y LEGAL: "Política de tratamiento de datos" y "Términos de uso" (pantalla 10c).
- **Botón "Cerrar sesión".** Pide confirmar en un diálogo:
  - Con "Ingresar con huella, rostro o PIN" activo: "Podrás volver a entrar con tu huella, rostro o PIN. Tus datos se quedan guardados y cifrados en este celular." con "Cerrar sesión", "Cerrar sesión y borrar los datos de este celular" (en rojo, pensado para celulares compartidos) y "Cancelar".
  - Con el ajuste apagado: "Para volver a entrar necesitarás tu correo y tu contraseña. Tus datos se borrarán de este celular." y una sola acción, el borrado total.
- En modo desarrollo, las herramientas de desarrollo.
- **Enlace "Eliminar mi cuenta"** en rojo, que abre un diálogo de confirmación explicando que la acción es permanente.

La versión de la app al pie ("MisLukas 1.0.0") del boceto no se muestra en el MVP: requiere un paquete que no está en el stack.

**Decisiones de diseño.** La eliminación de cuenta se ubica al final y en rojo para que sea fácil de encontrar cuando se busca, pero difícil de activar por error. Además de ser una buena práctica, es un requisito de las tiendas de aplicaciones.

**Pantalla 10a. Nombre**

Botón Volver, título "Nombre" y el texto "Así te saludamos en MisLukas. Tu correo no se puede cambiar.". Campo **NOMBRE** con el valor actual (máximo 60 caracteres, las reglas del registro) y campo **CORREO ELECTRÓNICO** deshabilitado. "Guardar" está deshabilitado mientras el nombre no cambie o no sea válido. Guardar requiere conexión; sin ella se muestra "Necesitas conexión a internet para guardar el cambio." y lo escrito se conserva. Al guardar, vuelve al Perfil con "Nombre actualizado" y el nombre nuevo se ve en toda la app (Perfil, Inicio y la pantalla de desbloqueo) sin cerrar sesión.

**Pantalla 10b. Cambiar contraseña**

Botón Volver, título "Cambiar contraseña" y tres campos con ojo: **CONTRASEÑA ACTUAL**, **CONTRASEÑA NUEVA** (con la barra de fortaleza y la lista de requisitos del registro) y **REPETIR CONTRASEÑA NUEVA**. Debajo: "Al cambiarla, cerramos tu sesión en los demás dispositivos. En este celular seguirás dentro.". Mensajes: "La contraseña actual no es correcta." (con la misma espera creciente del inicio de sesión), "La nueva contraseña debe ser distinta de la actual.", "Las contraseñas no coinciden." y, sin conexión, "Necesitas conexión a internet para cambiar la contraseña.". Al terminar, vuelve al Perfil con "Contraseña actualizada".

**Pantalla 10c. Política de datos y Términos de uso**

Una sola pantalla para los dos documentos, con botón Volver, el título ("Política de datos" o "Términos de uso"), la versión y vigencia destacada ("Versión 1 · vigente desde el 30 de noviembre de 2026") y el texto oficial desplazable. El texto viene de `docs/legal/` incluido en la app, así que se lee sin conexión. Se abre desde el Perfil y desde los enlaces del registro, también sin sesión; al volver al registro, el formulario conserva lo escrito.

**C. Bienvenida**

**Pantalla 11. Bienvenida _(por diseñar)_**

**Objetivo.** Que un usuario nuevo empiece con su dinero del mes registrado y, si quiere, con presupuestos, para que el disponible y las alertas del 75% y del 100% tengan sentido desde el primer gasto.

**Cuándo aparece.** Una sola vez, a un usuario sin ningún dato propio (movimientos, presupuestos ni categorías propias, aunque estén eliminados), después de la primera sincronización exitosa. Así, quien ya tiene datos en la nube y entra desde un celular nuevo no la ve, porque la sincronización ya los descargó. Si el primer inicio de sesión es sin conexión, se pospone hasta que una sincronización salga bien; si mientras tanto el usuario registra algo, ya no aparece. Con los datos de demostración (solo en desarrollo) tampoco aparece. Se abre encima de la pantalla visible y, al cerrarla, el usuario vuelve a donde estaba.

**Especificación.** Dos pasos con indicador de progreso ("Paso 1 de 2"), botón Volver arriba y las acciones fijas abajo:

1. **Ingresos:** título "¿Con cuánto dinero cuentas este mes?" y el texto "Registra tus ingresos para ver cuánto tienes disponible. Puedes cambiarlos después". Cada ingreso es una tarjeta con **VALOR DEL INGRESO** y **DESCRIPCIÓN**; el primero trae "Salario". El botón "Agregar otro ingreso" suma tarjetas (hasta cinco) y, desde la segunda, cada una tiene un botón para quitarla. Los ingresos se registran con la fecha de hoy. Botones "Continuar" (requiere un valor mayor que cero en cada ingreso) y "Omitir".
2. **Presupuestos (opcional):** título "Define tus presupuestos" y el texto "Opcional. Te avisaremos al llegar al 75% y al 100% de cada uno". Una tarjeta por categoría de gasto, con su ícono y el campo del límite mensual. Botones "Guardar presupuestos" (requiere al menos un límite) y "Omitir".

**Comportamiento.**

- Omitir en el paso 1 pasa al paso 2; terminar u omitir el paso 2 cierra la bienvenida.
- Volver (o el botón atrás del sistema) en el paso 2 regresa al paso 1 con lo escrito. Si se continúa otra vez, los ingresos ya guardados se actualizan y los quitados se eliminan: nunca se duplican. En el paso 1, Volver cierra la bienvenida.
- Al cerrarla, por cualquier camino, queda marcada como completada y no vuelve a salir en este celular. La marca se guarda en la base local, así que se borra al cerrar sesión o al entrar otro usuario.

**Estados.** Guardando: el botón principal muestra el indicador de progreso y los demás se deshabilitan. Error: mensaje breve en rojo; lo ya guardado no se pierde. Sin conexión: funciona igual, porque todo se guarda en el celular y se sincroniza después.

**Limitación conocida.** La marca es solo del dispositivo. Un usuario que omitió la bienvenida sin registrar nada la verá de nuevo si entra desde otro celular. Se acepta en el MVP para no agregar columnas en el servidor.

**Decisiones de diseño.** La bienvenida no pide nada obligatorio: cada paso se puede omitir, porque el objetivo es ayudar a empezar, no poner una barrera. Preguntar por el dinero del mes en lugar de por un "saldo" mantiene un solo concepto (ingresos), el mismo que usan el disponible y el simulador.

**D. Historial y presupuestos**

**Pantalla 12. Historial _(por diseñar)_**

**Objetivo.** Consultar todos los movimientos, no solo los últimos, y llegar a cualquiera para editarlo o eliminarlo (RF-22).

**Especificación.**

- Encabezado con botón Volver y el título "Historial".
- Selector **Todos | Gastos | Ingresos**, el mismo componente del selector Gasto | Ingreso, con la etiqueta para lectores de pantalla "Tipo de movimiento".
- Con Todos o Gastos, chips de categoría: "Todas" (seleccionada por defecto), Mercado, Transporte, Ocio, Servicios, Restaurantes y Otros. Con Ingresos los chips se ocultan, porque un ingreso no tiene categoría que elegir.
- Los movimientos agrupados por mes, del más reciente al más antiguo. Cada mes tiene su título ("Octubre 2026") y sus totales en una línea: "+\$4.250.000 ingresos · -\$2.375.680 gastos"; con un filtro de tipo, solo el total que aplica.
- Cada movimiento usa la misma tarjeta de Inicio (ícono de categoría, nombre, categoría y fecha, monto con signo) y el ícono de pendiente de sincronizar cuando corresponde. Los eliminados no aparecen.
- Al llegar al final se cargan los meses anteriores, tres a la vez, con un indicador de progreso. Así la pantalla no lee todos los movimientos de golpe.

**Acciones.** Filtrar por tipo y por categoría; tocar un movimiento para abrir "Editar movimiento" (pantalla 7), donde se puede guardar o eliminar; deslizar hacia abajo para sincronizar.

**Estados.** Cargando: indicador de progreso. Vacío sin filtro: "Aún no tienes movimientos" con el botón "Registrar un movimiento". Vacío con filtro: "No hay movimientos con este filtro" y la sugerencia de probar otro. Error: banner rojo "No pudimos cargar tu historial". Sin conexión: funciona igual, porque lee la base del celular.

**Pantalla 13. Presupuestos _(por diseñar)_**

**Objetivo.** Ver cómo va cada presupuesto del mes y crearlo, cambiarlo o quitarlo en cualquier momento, no solo en la bienvenida (RF-52).

**Especificación.**

- Encabezado con botón Volver, el título "Presupuestos" y el mes actual ("Octubre 2026"), y el texto "Te avisaremos al llegar al 75% y al 100% de cada uno. Cada mes empieza con los límites del mes anterior".
- Una tarjeta por categoría de gasto (Mercado, Transporte, Ocio, Servicios, Restaurantes y Otros), con su ícono y nombre:
  - Con presupuesto: "Gastado \$897.000 de \$1.150.000", una barra proporcional (azul bajo el 75%, amarilla desde el 75% y roja desde el 100%) y el texto "78% · Te quedan \$253.000" o "112% · Superaste el límite por \$X". El porcentaje escrito evita depender del color.
  - Sin presupuesto: "Sin presupuesto. Toca para definirlo".
- Al tocar una tarjeta se abre en ella el campo **LÍMITE MENSUAL DE …** (el mismo de la bienvenida) con "Guardar", "Cancelar" y, si ya existe, "Quitar presupuesto" en rojo, que pide confirmación. Solo una tarjeta se edita a la vez.

**Comportamiento.** El límite debe ser un valor entero mayor que cero. Quitar un presupuesto lo elimina solo de este mes: no vuelve a aparecer en el mes aunque se abra la app de nuevo. Al empezar un mes sin presupuestos, la app copia los del último mes que tuvo (RF-53); si el usuario los había quitado todos, no copia nada.

**Estados.** Cargando: indicador de progreso. Guardando: el botón muestra el indicador y los demás se deshabilitan. Error: banner rojo al cargar y mensaje breve al guardar. Éxito: "Presupuesto guardado" o "Presupuesto quitado". Sin conexión: funciona igual y se sincroniza después.

## 5.3 Estados de la interfaz

Una pantalla no se ve igual todo el tiempo. Además de su estado normal, con datos, cada pantalla debe contemplar qué mostrar mientras carga, cuando no tiene información, cuando algo falla y cuando no hay conexión. Diseñar estos estados desde el principio evita pantallas en blanco o mensajes técnicos que confunden al usuario.

| **Estado**               | **Cuando ocurre**                                                                | **Cómo se muestra**                                                                                                                                                                                                                                                           |
| ------------------------ | -------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Cargando                 | Mientras se procesa la foto del recibo, se inicia sesión o se sincroniza.        | Los botones muestran un indicador de progreso y se deshabilitan para evitar toques repetidos. En listas y tarjetas se usan bloques grises animados con la forma del contenido (_skeleton_). En el OCR se muestra el mensaje "Leyendo tu recibo…".                             |
| Vacío                    | El usuario es nuevo o no tiene movimientos en el mes.                            | Una ilustración sencilla, un mensaje amable ("Aún no tienes movimientos este mes") y un botón que lleva directamente a registrar el primer gasto. En el simulador: "Necesitamos al menos un mes de datos para calcular tu ahorro".                                            |
| Error                    | Falla la lectura del recibo, un dato es inválido o hay credenciales incorrectas. | Mensajes en lenguaje claro que explican qué pasó y cómo seguir. En los campos, borde rojo y texto debajo. En errores generales, un banner rojo suave. Si falla el OCR: "No pudimos leer el recibo. Puedes ingresar el valor manualmente".                                     |
| Sin conexión             | El dispositivo no tiene internet.                                                | Un indicador discreto en la parte superior ("Sin conexión. Tus cambios se guardarán en el celular"). La aplicación sigue funcionando con normalidad. Solo se deshabilitan las acciones que requieren servidor, como iniciar sesión por primera vez o recuperar la contraseña. |
| Pendiente de sincronizar | Hay movimientos guardados localmente que aún no llegan a la nube.                | Un ícono pequeño de nube con reloj junto a cada movimiento pendiente, y el conteo de cambios pendientes en el perfil. Al sincronizar, el ícono desaparece sin interrumpir al usuario.                                                                                         |
| Éxito                    | Se guarda un gasto, se crea la cuenta o se cambia la contraseña.                 | Un mensaje breve en verde en la parte inferior ("Gasto guardado") que desaparece solo, sin exigir que el usuario lo cierre.                                                                                                                                                   |

## 5.4 Guía de estilo

La guía de estilo reúne las decisiones visuales que se aplican en toda la aplicación. Su propósito es mantener la consistencia entre pantallas y servir como referencia al implementar la interfaz en Flutter, donde estos valores se definirán como constantes del tema de la aplicación.

5.4.1 Paleta De Colores

| **Rol**          | **Color**                    | **Uso**                                                                                 |
| ---------------- | ---------------------------- | --------------------------------------------------------------------------------------- |
| Primario         | Azul #2563EB                 | Tarjeta principal, enlaces, elementos seleccionados, pestaña activa y datos destacados. |
| Acción principal | Gris muy oscuro #111827      | Botones principales: Iniciar sesión, Nuevo gasto, Continuar, Guardar gasto.             |
| Fondo            | Gris muy claro #F8FAFC       | Fondo general de las pantallas.                                                         |
| Superficie       | Blanco #FFFFFF               | Tarjetas, campos de texto y barra de navegación.                                        |
| Texto principal  | Gris muy oscuro #111827      | Títulos, montos y textos importantes.                                                   |
| Texto secundario | Gris medio #6B7280           | Subtítulos, fechas, categorías y descripciones.                                         |
| Éxito e ingresos | Verde #16A34A                | Ingresos, reducciones de gasto, confirmaciones y ganancias del simulador.               |
| Error y aumentos | Rojo #DC2626                 | Errores, aumentos de gasto y acciones destructivas.                                     |
| Alerta           | Fondo #FEF9C3, borde #FDE68A | Alertas de presupuesto y sugerencias.                                                   |

**Colores de categoría.** Cada categoría tiene un color propio que se mantiene en toda la aplicación, en los íconos de los movimientos, en el gráfico de dona y en la comparación mensual. Así el usuario asocia cada color con una categoría sin tener que leer:

- Mercado: azul
- Transporte: naranja
- Ocio: morado
- Servicios: verde azulado
- Otros: coral
- Ingresos: verde

**Justificación.** El azul transmite confianza y estabilidad, cualidades importantes en una aplicación financiera. Para la acción principal se eligió un tono casi negro en lugar del azul, para diferenciar claramente "lo que puedo hacer" de "la información que estoy viendo". El verde y el rojo siguen convenciones ampliamente reconocidas para ganancias y pérdidas, y se complementan siempre con signos (+ y −) para no depender solo del color.

5.4.2 Tipografía

Se utiliza una tipografía sans-serif geométrica, DM Sans o una similar, por su buena legibilidad en pantallas pequeñas y la claridad de sus números, algo fundamental en una aplicación donde casi todo son cifras.

| **Estilo**         | **Tamaño aproximado** | **Peso**        | **Uso**                                                   |
| ------------------ | --------------------- | --------------- | --------------------------------------------------------- |
| Monto principal    | 32 px                 | Negrita         | Disponible del mes, total de reportes, ahorro promedio.   |
| Título de pantalla | 22 px                 | Negrita         | "Simulador de ahorro", "Tus gastos de septiembre".        |
| Título de sección  | 16–18 px              | Semi negrita    | "Últimos movimientos", "Por categoría".                   |
| Cuerpo             | 14–15 px              | Regular / media | Nombres de movimientos, descripciones, textos de botones. |
| Texto secundario   | 12–13 px              | Regular         | Fechas, categorías, notas explicativas.                   |
| Etiqueta de campo  | 11 px, mayúsculas     | Semi negrita    | "CORREO ELECTRÓNICO", "VALOR DETECTADO".                  |

5.4.3 Iconografía

Se usan íconos de línea con un grosor uniforme y esquinas redondeadas, acordes con el estilo general de la interfaz. Los íconos de categoría se presentan dentro de un cuadrado de esquinas redondeadas con fondo pastel del color de la categoría. Los íconos siempre acompañan a un texto y no lo reemplazan, salvo en casos universalmente reconocidos como cerrar (X), volver (flecha) o mostrar contraseña (ojo).

5.4.4 Espaciado y forma

- **Retícula base de 8 px:** todos los márgenes y separaciones son múltiplos de 4 u 8 (8, 12, 16, 24 px). Esto da un ritmo visual ordenado y facilita la implementación.
- **Márgenes laterales** de 16 a 20 px en todas las pantallas.
- **Bordes redondeados:**
  - 16 px en la tarjeta principal.
  - 12 px en tarjetas, botones y campos.
  - 8 px en los chips.
- **Profundidad:** las tarjetas se separan del fondo con un borde gris muy sutil en lugar de sombras marcadas, lo que mantiene la interfaz limpia.

5.4.5 Componentes reutilizables

| Componente                   | Descripción                                                                                                                        | Dónde se usa                                                      |
| ---------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| Botón principal              | Fondo oscuro, texto blanco, ancho completo, 48–52 px de alto. Estados: normal, presionado, cargando y deshabilitado (gris).        | Todas las pantallas con una acción principal.                     |
| Botón secundario             | Fondo blanco con borde gris.                                                                                                       | Google y Apple, Cerrar sesión.                                    |
| Campo de texto               | Etiqueta en mayúsculas arriba, fondo blanco, borde gris. Borde azul al enfocar y rojo con mensaje de error cuando hay un problema. | Formularios de autenticación, valor y nota del gasto.             |
| Tarjeta                      | Fondo blanco, esquinas de 12 px y borde sutil.                                                                                     | Movimientos, reportes, controles del simulador.                   |
| Tarjeta de movimiento        | Ícono de categoría, nombre, categoría y fecha, y monto a la derecha con color según el tipo.                                       | Inicio e historial.                                               |
| Tarjeta seleccionable        | Tarjeta con ícono, título, descripción e indicador tipo radio; borde azul al seleccionarse.                                        | Nuevo gasto.                                                      |
| Chip                         | Etiqueta seleccionable con borde; al seleccionarse, fondo azul claro y borde azul.                                                 | Categorías en Confirma los datos.                                 |
| Banner                       | Franja con ícono, título y texto, en variantes de alerta (amarillo), éxito (verde) y error (rojo).                                 | Alerta de presupuesto, recibo leído, errores de inicio de sesión. |
| Selector de pestañas         | Dos opciones en un contenedor gris; la activa con fondo blanco.                                                                    | Inicio de sesión / Registro, Gasto / Ingreso.                     |
| Barra de navegación inferior | Cuatro pestañas con ícono y etiqueta; la activa en azul.                                                                           | Inicio, Reportes, Simulador, Perfil.                              |

5.4.6 Modo oscuro

La app tiene modo claro y oscuro. Por defecto sigue el modo del celular ("Automático"); el usuario lo cambia con el botón de Inicio o en Perfil › Preferencias › Apariencia. La preferencia se guarda en el almacenamiento seguro del dispositivo, se lee antes de abrir la app (el login ya sale en el modo elegido) y no se borra con "Cerrar sesión y borrar los datos de este celular": es del dispositivo, no de los datos.

Los colores son tokens por brillo (`AppPalette`, una `ThemeExtension` con `light` y `dark`) que los widgets leen con `context.palette`; ningún widget usa colores sueltos. La paleta clara es la de 5.4.1, sin cambios.

| **Token**                         | **Claro**             | **Oscuro**            | **Uso**                                                      |
| --------------------------------- | --------------------- | --------------------- | ------------------------------------------------------------ |
| background                        | #F8FAFC               | #0B1220               | Fondo de las pantallas.                                      |
| surface                           | #FFFFFF               | #151E2E               | Tarjetas, campos, barra inferior, diálogos.                  |
| surfaceMuted                      | #F1F5F9               | #1E293B               | Selector de pestañas, sin conexión, campo bloqueado.         |
| selectedSegment                   | #FFFFFF               | #334155               | Opción activa del selector de pestañas.                      |
| border                            | #E5E7EB               | #2B3A52               | Borde de tarjetas y divisores (decorativo).                  |
| controlBorder                     | #E5E7EB               | #64748B               | Borde de campos, botones con borde, chips y casillas.        |
| textPrimary / textSecondary       | #111827 / #6B7280     | #F1F5F9 / #94A3B8     | Texto principal y secundario.                                |
| primary / primaryLight            | #2563EB / #EFF6FF     | #60A5FA / #162447     | Enlaces, selección, pestaña activa / fondo de lo seleccionado. |
| action / onAction                 | #111827 / #FFFFFF     | #F1F5F9 / #0B1220     | Botón principal y su texto.                                  |
| disabled / onDisabled             | #D1D5DB / #FFFFFF     | #64748B / #0B1220     | Botón deshabilitado, serie gris de las barras.               |
| brandFill / onBrandFill           | #2563EB / #FFFFFF     | #2563EB / #FFFFFF     | Tarjeta de saldo y "Área detectada": iguales en los dos modos. |
| success · fondo · texto · borde   | #16A34A · #DCFCE7 · #16A34A · #BBF7D0 | #4ADE80 · #0F2A1C · #86EFAC · #166534 | Ingresos, banners de éxito. |
| error · fondo · texto · borde     | #DC2626 · #FEE2E2 · #DC2626 · #FECACA | #F87171 · #3B1519 · #FCA5A5 · #7F1D1D | Errores, gastos que suben. |
| warning · fondo · texto · borde   | #F59E0B · #FEF9C3 · #854D0E · #FDE68A | #FBBF24 · #2A2008 · #FCD34D · #854D0E | Alertas de presupuesto.    |
| info · fondo · texto · borde      | — · #EFF6FF · #2563EB · #BFDBFE       | — · #162447 · #93C5FD · #1E3A8A       | Banner informativo.        |
| snackSuccess / snackError / snackInfo | #16A34A / #DC2626 / #111827 | #166534 / #B91C1C / #2B3A52 | Fondo de los avisos breves (texto blanco). |
| camera / onCamera                 | #111827 / #FFFFFF     | #111827 / #FFFFFF     | Visor de la cámara y vista previa del recibo (siempre oscuros). |
| Categorías                        | Mercado #2563EB, Transporte #F59E0B, Ocio #8B5CF6, Servicios #0D9488, Restaurantes #DB2777, Otros #F87171, Ingreso #16A34A | Mercado #60A5FA, Transporte #FBBF24, Ocio #A78BFA, Servicios #2DD4BF, Restaurantes #F472B6, Otros #F87171, Ingreso #4ADE80 | Íconos, dona y comparación. |

El fondo pastel de cada categoría es su color mezclado con `surface`: al 12% en claro y al 18% en oscuro.

**Contraste (WCAG 2.2 AA).** En oscuro, todo texto llega a 4,5:1 y los bordes de controles a 3:1 (lo comprueba `test/core/theme/app_palette_contrast_test.dart`). Ajustes sobre la paleta aprobada: `controlBorder` #64748B (con #2B3A52 los campos daban 1,5:1), `disabled` #64748B, `selectedSegment` #334155 y los fondos de los avisos breves, para que el texto blanco llegue a 4,5:1.

**Barras del sistema y arranque.** Los íconos de las barras de estado y navegación toman el brillo del tema (`SystemUiOverlayStyle`). En Android, el arranque con el celular en modo oscuro usa el fondo #0B1220 (`values-night/styles.xml`), sin parpadeo blanco.

## 5.5 Principios de diseño móvil aplicados

El diseño de MisLukas se basa en principios reconocidos de diseño de interfaces móviles, tomados principalmente de las guías de Material Design (Google) y Human Interface Guidelines (Apple), y de las heurísticas de usabilidad de Jakob Nielsen. A continuación, explicamos cómo se aplica cada uno.

**Zonas táctiles adecuadas.** Los dedos son mucho menos precisos que un cursor. Material Design recomienda áreas táctiles de al menos 48 × 48 dp y Apple de 44 × 44 pt. En MisLukas, todos los elementos interactivos (botones, chips, tarjetas de movimiento, íconos del encabezado y pestañas) cumplen como mínimo 48 dp, incluso cuando el ícono visible es más pequeño.

**Acción principal al alcance del pulgar.** La mayoría de personas usa el celular con una mano, y la zona inferior de la pantalla es la más fácil de alcanzar con el pulgar. Por eso los botones principales (Nuevo gasto, Continuar, Guardar gasto, Iniciar sesión) y la barra de navegación se ubican en la parte inferior. Los elementos de la parte superior, como cerrar o volver, son acciones menos frecuentes.

**Jerarquía visual.** Cada pantalla tiene un elemento dominante que responde a su propósito: el disponible en Inicio, el valor detectado en Confirma los datos, el total en Reportes y el ahorro promedio en el Simulador. Se destacan con tamaño, peso y color, mientras que la información de apoyo usa tamaños menores y tonos grises. Así el usuario entiende lo más importante sin leer toda la pantalla.

**Feedback inmediato.** El usuario siempre debe saber qué está pasando, lo que corresponde a la heurística de visibilidad del estado del sistema. En MisLukas esto se refleja en:

Los requisitos de contraseña que se marcan mientras se escribe.

El banner "Recibo leído correctamente" después del OCR.

El recálculo instantáneo del simulador.

El mensaje "Gasto guardado" al terminar un registro.

Los indicadores de carga y de sincronización pendiente.

**Prevención de errores.** Es mejor evitar un error que explicarlo después. Por eso:

El botón "Crear cuenta" permanece deshabilitado hasta que el formulario es válido.

El valor detectado por el OCR siempre puede corregirse antes de guardar.

La eliminación de cuenta pide confirmación.

El campo de valor solo acepta números.

**Consistencia.** Los mismos componentes se comportan igual en todas las pantallas: un chip seleccionado siempre se ve igual, el botón principal siempre está abajo y los ingresos siempre son verdes. Esto reduce lo que el usuario tiene que aprender y le da confianza.

**Reconocer antes que recordar.** Las categorías se eligen con chips visibles en lugar de escribirse, cada una tiene su propio ícono y color, y las opciones de registro incluyen una descripción. El usuario no necesita memorizar nada para usar la aplicación.

**Accesibilidad.**

El contraste entre texto y fondo cumple la relación mínima de 4,5:1 de las pautas WCAG 2.1 nivel AA.

La interfaz se adaptará al tamaño de texto configurado en el sistema.

La información nunca depende solo del color: los montos llevan signo y las variaciones, porcentaje.

Los íconos y botones tendrán etiquetas para lectores de pantalla (TalkBack y VoiceOver).

## 5.6 estados de los bocetos

Los bocetos presentados son **prototipos de alta fidelidad construidos en Figma**. Representan la apariencia y el flujo previstos de la aplicación, pero no son la aplicación final: su propósito es validar el diseño antes de invertir tiempo en desarrollo. Los datos que muestran (nombres, montos, comercios) son ficticios. Durante la implementación en Flutter, el diseño puede ajustarse según lo que se aprenda en las pruebas con usuarios y según las particularidades de cada sistema operativo.

Estado actual de las pantallas:

| **Pantalla**                                 | **Estado**                        |
| -------------------------------------------- | --------------------------------- |
| 1\. Inicio de sesión                         | Boceto terminado                  |
| 2\. Registro                                 | Boceto terminado                  |
| 3\. Recuperar contraseña                     | Especificada, pendiente de boceto |
| 4\. Desbloqueo                               | Especificada, pendiente de boceto |
| 5\. Inicio                                   | Boceto terminado                  |
| 6\. Nuevo gasto                              | Boceto terminado                  |
| 7\. Confirma los datos (con recibo y manual) | Boceto terminado                  |
| 8\. Reportes                                 | Boceto terminado                  |
| 9\. Simulador de ahorro                      | Boceto terminado                  |
| 10\. Perfil                                  | Especificada, pendiente de boceto |
| 6\. Nuevo movimiento (variante Ingreso)      | Especificada, pendiente de boceto |
| 11\. Bienvenida                              | Especificada, pendiente de boceto |
| 12\. Historial                               | Especificada, pendiente de boceto |
| 13\. Presupuestos                            | Especificada, pendiente de boceto |
