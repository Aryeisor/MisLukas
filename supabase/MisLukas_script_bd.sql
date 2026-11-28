-- =============================================================================
--  MisLukas · Script de la base de datos (Supabase / PostgreSQL)
--  Diseño Móvil - Software · FESC · Previo final
--  Integrantes: Miguel Madariaga, Cristhian Robles, Dani Carvajal.
--  Repositorio: https://github.com/Aryeisor/MisLukas  (carpeta supabase/)
-- =============================================================================
--
--  QUÉ CONTIENE
--  Las 9 migraciones del servidor unidas en el orden en que se ejecutan:
--
--    001  Funciones comunes de los triggers (sincronizado_en, actualizado_en,
--         validación de que la categoría pertenece al usuario)
--    002  Tabla categorias + 7 categorías predeterminadas + RLS
--    003  Tabla movimientos (gastos e ingresos) + RLS
--    004  Tabla presupuestos (límite mensual por categoría) + RLS
--    005  Tabla recibos (datos detectados por OCR) + RLS
--    006  Tabla perfiles + trigger de registro en auth.users
--         (guarda la aceptación de la política de datos, Ley 1581)
--    007  Bucket privado "recibos" de Storage y sus políticas
--    008  Índice único de recibos por (usuario_id, movimiento_id)
--    009  Sincronización: "la última escritura gana" y "la eliminación
--         prevalece" (trigger en las 4 tablas) + función eliminar_mi_cuenta()
--
--  MODELO DE DATOS (resumen)
--    auth.users 1──1 perfiles
--    auth.users 1──N categorias (usuario_id null = predeterminada)
--    auth.users 1──N movimientos N──1 categorias
--    auth.users 1──N presupuestos N──1 categorias
--    movimientos 1──0..1 recibos
--
--  SEGURIDAD
--    Todas las tablas tienen Row Level Security: cada usuario solo lee y
--    escribe sus propias filas (auth.uid() = usuario_id). El rol anónimo no
--    tiene permisos. El borrado es lógico (columna eliminado_en).
--
--  CÓMO EJECUTARLO
--    Requiere un proyecto de Supabase (usa los esquemas auth y storage que
--    Supabase crea automáticamente; no funciona en un PostgreSQL vacío).
--    1. Panel de Supabase → SQL Editor → New query.
--    2. Pegar este archivo completo y pulsar Run.
--    3. Si pregunta por una "destructive operation", confirmar: son los
--       "drop policy if exists" que hacen el script repetible.
--    Cada bloque va entre begin; ... commit;. El script es repetible: si se
--    ejecuta dos veces no duplica datos ni da error.
--
--  VERIFICACIÓN (opcional)
--    supabase/verify.sql crea usuarios temporales, prueba las políticas RLS y
--    lo revierte todo. Todas las filas del resultado deben decir OK.
-- =============================================================================



-- #############################################################################
-- ##  001_funciones_comunes.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5B · 001: funciones comunes de los triggers
-- Ejecutar en el SQL Editor. Todo el archivo es una transacción: si algo falla,
-- no queda nada aplicado.
-- =============================================================================

begin;

-- Asigna la hora del servidor a cada fila recibida (docs/06 §6.4.3). El pull
-- de la Fase 5C usa sincronizado_en como cursor; el cliente nunca la envía y,
-- si lo hiciera, este trigger la sobrescribe.
create or replace function public.asignar_sincronizado_en()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.sincronizado_en := now();
  return new;
end;
$$;

-- Mantiene actualizado_en en tablas que no se sincronizan (perfiles).
create or replace function public.asignar_actualizado_en()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.actualizado_en := now();
  return new;
end;
$$;

-- La categoría de un movimiento o presupuesto debe ser predeterminada
-- (usuario_id null) o del mismo usuario. La llave foránea solo comprueba que
-- exista, no de quién es.
create or replace function public.validar_categoria_del_usuario()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if not exists (
    select 1
    from public.categorias c
    where c.id = new.categoria_id
      and (c.usuario_id is null or c.usuario_id = new.usuario_id)
  ) then
    raise exception 'La categoría no existe o no pertenece al usuario'
      using errcode = '23503';
  end if;
  return new;
end;
$$;

-- Son funciones de trigger: nadie debe llamarlas directamente.
revoke execute on function public.asignar_sincronizado_en() from public, anon, authenticated;
revoke execute on function public.asignar_actualizado_en() from public, anon, authenticated;
revoke execute on function public.validar_categoria_del_usuario() from public, anon, authenticated;

commit;


-- #############################################################################
-- ##  002_categorias.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5B · 002: categorías
-- Las predeterminadas son filas globales con usuario_id null (docs/06 §6.4.1,
-- docs/08 §8.5.2): todos las leen y nadie las modifica. Sus UUID son los de
-- DefaultCategory (lib/features/budgets/domain/entities/default_categories.dart)
-- y no se deben cambiar nunca.
-- =============================================================================

begin;

create table if not exists public.categorias (
  id uuid primary key,
  -- Null solo en las predeterminadas. Las políticas impiden escribir null.
  usuario_id uuid default auth.uid() references auth.users (id) on delete cascade,
  nombre text not null
    constraint categorias_nombre_check check (char_length(nombre) between 1 and 60),
  tipo text not null
    constraint categorias_tipo_check check (tipo in ('gasto', 'ingreso')),
  icono text
    constraint categorias_icono_check check (char_length(icono) <= 40),
  color text
    constraint categorias_color_check check (char_length(color) <= 20),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  eliminado_en timestamptz,
  sincronizado_en timestamptz not null default now()
);

-- Pull de la Fase 5C: "lo mío modificado desde X".
create index if not exists categorias_usuario_sincronizado_idx
  on public.categorias (usuario_id, sincronizado_en);

create or replace trigger categorias_asignar_sincronizado_en
  before insert or update on public.categorias
  for each row execute function public.asignar_sincronizado_en();

-- Categorías predeterminadas: mismos UUID, nombres, tipo, icono y fecha de
-- creación que la base local (defaultCategoriesCreatedAt = 2026-01-01 UTC).
insert into public.categorias (id, usuario_id, nombre, tipo, icono, creado_en, actualizado_en)
values
  ('2909b516-0ab3-493e-b8e8-90f8ccf28aed', null, 'Mercado',      'gasto',   'mercado',      '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z'),
  ('3a406a70-09bd-4b1e-b945-1b2600f5bb12', null, 'Transporte',   'gasto',   'transporte',   '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z'),
  ('69f498cd-1f9f-4c86-bcb5-166d76cec417', null, 'Ocio',         'gasto',   'ocio',         '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z'),
  ('cabdf6bb-527d-477d-a489-bad388d5c482', null, 'Servicios',    'gasto',   'servicios',    '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z'),
  ('36b145c6-2ea6-4067-b264-5d69270f0367', null, 'Restaurantes', 'gasto',   'restaurantes', '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z'),
  ('14ba8c36-dfee-4253-ab2e-13ac6ef7ebd0', null, 'Otros',        'gasto',   'otros',        '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z'),
  ('7d4c2cae-fe7f-4353-80ac-2947009b026d', null, 'Ingreso',      'ingreso', 'ingreso',      '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z')
on conflict (id) do nothing;

-- Seguridad ------------------------------------------------------------------

alter table public.categorias enable row level security;

drop policy if exists categorias_select on public.categorias;
create policy categorias_select on public.categorias
  for select to authenticated
  using (usuario_id is null or (select auth.uid()) = usuario_id);

drop policy if exists categorias_insert_propias on public.categorias;
create policy categorias_insert_propias on public.categorias
  for insert to authenticated
  with check ((select auth.uid()) = usuario_id);

drop policy if exists categorias_update_propias on public.categorias;
create policy categorias_update_propias on public.categorias
  for update to authenticated
  using ((select auth.uid()) = usuario_id)
  with check ((select auth.uid()) = usuario_id);

-- Sin política ni permiso de delete: el borrado es lógico (eliminado_en).
revoke all on table public.categorias from anon, authenticated;
grant select, insert, update on table public.categorias to authenticated;

commit;


-- #############################################################################
-- ##  003_movimientos.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5B · 003: movimientos
-- =============================================================================

begin;

create table if not exists public.movimientos (
  id uuid primary key,
  usuario_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  categoria_id uuid not null references public.categorias (id),
  -- Para agregar un tipo (por ejemplo 'saldo_inicial') basta una migración:
  --   alter table public.movimientos
  --     drop constraint movimientos_tipo_check,
  --     add constraint movimientos_tipo_check
  --       check (tipo in ('gasto', 'ingreso', 'saldo_inicial'));
  tipo text not null
    constraint movimientos_tipo_check check (tipo in ('gasto', 'ingreso')),
  -- Pesos colombianos sin decimales.
  monto bigint not null
    constraint movimientos_monto_check check (monto > 0),
  fecha date not null,
  -- Mismos límites que la app (movementTextMaxLength = 200).
  descripcion text not null
    constraint movimientos_descripcion_check check (char_length(descripcion) between 1 and 200),
  nota text
    constraint movimientos_nota_check check (char_length(nota) <= 200),
  origen text not null
    constraint movimientos_origen_check check (origen in ('foto', 'manual')),
  cuenta text not null default 'principal'
    constraint movimientos_cuenta_check check (char_length(cuenta) between 1 and 40),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  eliminado_en timestamptz,
  sincronizado_en timestamptz not null default now(),
  -- Destino de la llave foránea compuesta de recibos: un recibo solo puede
  -- apuntar a un movimiento del mismo usuario. PostgreSQL exige una
  -- restricción única total (no parcial) como destino; como id ya es la llave
  -- primaria, nunca bloquea nada adicional.
  constraint movimientos_usuario_id_id_key unique (usuario_id, id)
);

create index if not exists movimientos_usuario_sincronizado_idx
  on public.movimientos (usuario_id, sincronizado_en);

create or replace trigger movimientos_asignar_sincronizado_en
  before insert or update on public.movimientos
  for each row execute function public.asignar_sincronizado_en();

create or replace trigger movimientos_validar_categoria
  before insert or update of categoria_id, usuario_id on public.movimientos
  for each row execute function public.validar_categoria_del_usuario();

-- Seguridad ------------------------------------------------------------------

alter table public.movimientos enable row level security;

drop policy if exists movimientos_select_propios on public.movimientos;
create policy movimientos_select_propios on public.movimientos
  for select to authenticated
  using ((select auth.uid()) = usuario_id);

drop policy if exists movimientos_insert_propios on public.movimientos;
create policy movimientos_insert_propios on public.movimientos
  for insert to authenticated
  with check ((select auth.uid()) = usuario_id);

drop policy if exists movimientos_update_propios on public.movimientos;
create policy movimientos_update_propios on public.movimientos
  for update to authenticated
  using ((select auth.uid()) = usuario_id)
  with check ((select auth.uid()) = usuario_id);

revoke all on table public.movimientos from anon, authenticated;
grant select, insert, update on table public.movimientos to authenticated;

commit;


-- #############################################################################
-- ##  004_presupuestos.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5B · 004: presupuestos
-- =============================================================================

begin;

create table if not exists public.presupuestos (
  id uuid primary key,
  usuario_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  categoria_id uuid not null references public.categorias (id),
  -- Primer día del mes.
  mes date not null
    constraint presupuestos_mes_check check (extract(day from mes) = 1),
  monto_limite bigint not null
    constraint presupuestos_monto_limite_check check (monto_limite > 0),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  eliminado_en timestamptz,
  sincronizado_en timestamptz not null default now()
);

-- Un presupuesto activo por usuario, categoría y mes. Es parcial para que,
-- tras eliminar uno (borrado lógico), se pueda crear otro con un id nuevo.
create unique index if not exists presupuestos_categoria_mes_activo_key
  on public.presupuestos (usuario_id, categoria_id, mes)
  where eliminado_en is null;

create index if not exists presupuestos_usuario_sincronizado_idx
  on public.presupuestos (usuario_id, sincronizado_en);

create or replace trigger presupuestos_asignar_sincronizado_en
  before insert or update on public.presupuestos
  for each row execute function public.asignar_sincronizado_en();

create or replace trigger presupuestos_validar_categoria
  before insert or update of categoria_id, usuario_id on public.presupuestos
  for each row execute function public.validar_categoria_del_usuario();

-- Seguridad ------------------------------------------------------------------

alter table public.presupuestos enable row level security;

drop policy if exists presupuestos_select_propios on public.presupuestos;
create policy presupuestos_select_propios on public.presupuestos
  for select to authenticated
  using ((select auth.uid()) = usuario_id);

drop policy if exists presupuestos_insert_propios on public.presupuestos;
create policy presupuestos_insert_propios on public.presupuestos
  for insert to authenticated
  with check ((select auth.uid()) = usuario_id);

drop policy if exists presupuestos_update_propios on public.presupuestos;
create policy presupuestos_update_propios on public.presupuestos
  for update to authenticated
  using ((select auth.uid()) = usuario_id)
  with check ((select auth.uid()) = usuario_id);

revoke all on table public.presupuestos from anon, authenticated;
grant select, insert, update on table public.presupuestos to authenticated;

commit;


-- #############################################################################
-- ##  005_recibos.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5B · 005: recibos
-- La ruta local de la imagen no sale del dispositivo. ruta_storage solo existe
-- si el usuario respalda sus recibos (Fase 6): {usuario_id}/{id}.jpg en el
-- bucket privado "recibos" (migración 007).
-- =============================================================================

begin;

create table if not exists public.recibos (
  id uuid primary key,
  usuario_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  movimiento_id uuid not null,
  ruta_storage text,
  total_detectado bigint
    constraint recibos_total_detectado_check check (total_detectado > 0),
  comercio_detectado text
    constraint recibos_comercio_detectado_check check (char_length(comercio_detectado) <= 200),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now(),
  eliminado_en timestamptz,
  sincronizado_en timestamptz not null default now(),
  -- La imagen respaldada debe estar en la carpeta del dueño del recibo.
  constraint recibos_ruta_storage_check check (
    char_length(ruta_storage) <= 200
    and starts_with(ruta_storage, usuario_id::text || '/')
  ),
  -- Compuesta: el movimiento debe ser del mismo usuario que el recibo.
  constraint recibos_movimiento_fkey foreign key (usuario_id, movimiento_id)
    references public.movimientos (usuario_id, id)
);

-- Un recibo activo por movimiento; los eliminados no cuentan. Incluye
-- usuario_id para que el recibo de otro usuario no choque con este índice
-- (23505) y lo rechace la llave foránea compuesta (23503): así el código de
-- error no revela si un movimiento ajeno existe (ver 008).
create unique index if not exists recibos_usuario_movimiento_activo_key
  on public.recibos (usuario_id, movimiento_id)
  where eliminado_en is null;

create index if not exists recibos_usuario_sincronizado_idx
  on public.recibos (usuario_id, sincronizado_en);

create or replace trigger recibos_asignar_sincronizado_en
  before insert or update on public.recibos
  for each row execute function public.asignar_sincronizado_en();

-- Seguridad ------------------------------------------------------------------

alter table public.recibos enable row level security;

drop policy if exists recibos_select_propios on public.recibos;
create policy recibos_select_propios on public.recibos
  for select to authenticated
  using ((select auth.uid()) = usuario_id);

drop policy if exists recibos_insert_propios on public.recibos;
create policy recibos_insert_propios on public.recibos
  for insert to authenticated
  with check ((select auth.uid()) = usuario_id);

drop policy if exists recibos_update_propios on public.recibos;
create policy recibos_update_propios on public.recibos
  for update to authenticated
  using ((select auth.uid()) = usuario_id)
  with check ((select auth.uid()) = usuario_id);

revoke all on table public.recibos from anon, authenticated;
grant select, insert, update on table public.recibos to authenticated;

commit;


-- #############################################################################
-- ##  006_perfiles.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5B · 006: perfiles
-- Se crea con un trigger al registrarse (auth.users). Guarda el nombre y la
-- versión de la política de tratamiento de datos aceptada, con su fecha, para
-- poder demostrar la autorización (docs/08 §8.9.1, Ley 1581). Su id es el del
-- usuario (docs/08 §8.5.2), por eso no lleva usuario_id.
-- =============================================================================

begin;

create table if not exists public.perfiles (
  id uuid primary key references auth.users (id) on delete cascade,
  -- Mismo límite que la app (nameMaxLength = 60).
  nombre text not null
    constraint perfiles_nombre_check check (char_length(nombre) between 1 and 60),
  politica_version text not null
    constraint perfiles_politica_version_check check (char_length(politica_version) between 1 and 20),
  politica_aceptada_en timestamptz not null default now(),
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now()
);

create or replace trigger perfiles_asignar_actualizado_en
  before update on public.perfiles
  for each row execute function public.asignar_actualizado_en();

-- Crea el perfil al registrarse. SECURITY DEFINER es necesario: la ejecuta
-- supabase_auth_admin, que no tiene permisos sobre public.perfiles. Solo
-- escribe la fila del usuario que se está creando (new.id).
create or replace function public.crear_perfil_de_usuario()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_nombre text := btrim(coalesce(new.raw_user_meta_data ->> 'nombre', ''));
  v_politica text := btrim(coalesce(new.raw_user_meta_data ->> 'politica_version', ''));
begin
  -- Equivalente en el servidor de la casilla de aceptación: sin versión de la
  -- política no hay registro.
  if v_politica = '' then
    raise exception 'Falta la aceptación de la política de tratamiento de datos'
      using errcode = '23514';
  end if;

  insert into public.perfiles (id, nombre, politica_version, politica_aceptada_en)
  values (new.id, v_nombre, v_politica, coalesce(new.created_at, now()));

  return new;
end;
$$;

revoke execute on function public.crear_perfil_de_usuario() from public, anon, authenticated;

create or replace trigger crear_perfil_al_registrarse
  after insert on auth.users
  for each row execute function public.crear_perfil_de_usuario();

-- Perfiles de los usuarios creados antes de este trigger (pruebas de 5A).
-- Los que no tengan nombre o versión de la política en sus metadatos se
-- omiten; verify.sql los lista.
insert into public.perfiles (id, nombre, politica_version, politica_aceptada_en)
select
  u.id,
  btrim(u.raw_user_meta_data ->> 'nombre'),
  btrim(u.raw_user_meta_data ->> 'politica_version'),
  u.created_at
from auth.users u
where char_length(btrim(coalesce(u.raw_user_meta_data ->> 'nombre', ''))) between 1 and 60
  and char_length(btrim(coalesce(u.raw_user_meta_data ->> 'politica_version', ''))) between 1 and 20
on conflict (id) do nothing;

-- Seguridad ------------------------------------------------------------------

alter table public.perfiles enable row level security;

drop policy if exists perfiles_select_propio on public.perfiles;
create policy perfiles_select_propio on public.perfiles
  for select to authenticated
  using ((select auth.uid()) = id);

drop policy if exists perfiles_update_propio on public.perfiles;
create policy perfiles_update_propio on public.perfiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Sin insert (lo hace el trigger) ni delete (la cuenta se elimina en 5C).
-- El usuario solo puede cambiar su nombre, no la política que aceptó.
revoke all on table public.perfiles from anon, authenticated;
grant select on table public.perfiles to authenticated;
grant update (nombre) on table public.perfiles to authenticated;

commit;


-- #############################################################################
-- ##  007_storage_recibos.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5B · 007: bucket privado de recibos
-- Ruta de cada archivo: {usuario_id}/{id_del_recibo}.jpg (docs/08 §8.5.5).
-- Sin acceso público: la app mostrará las imágenes con URLs firmadas.
-- =============================================================================

begin;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('recibos', 'recibos', false, 5242880, array['image/jpeg', 'image/png'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Cada usuario solo lee, sube y reemplaza archivos de su propia carpeta, sin
-- subcarpetas. Sin política de delete: el borrado de archivos llega en 5C.

drop policy if exists recibos_storage_select_propios on storage.objects;
create policy recibos_storage_select_propios on storage.objects
  for select to authenticated
  using (
    bucket_id = 'recibos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and array_length(storage.foldername(name), 1) = 1
  );

drop policy if exists recibos_storage_insert_propios on storage.objects;
create policy recibos_storage_insert_propios on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'recibos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and array_length(storage.foldername(name), 1) = 1
  );

drop policy if exists recibos_storage_update_propios on storage.objects;
create policy recibos_storage_update_propios on storage.objects
  for update to authenticated
  using (
    bucket_id = 'recibos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and array_length(storage.foldername(name), 1) = 1
  )
  with check (
    bucket_id = 'recibos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and array_length(storage.foldername(name), 1) = 1
  );

commit;


-- #############################################################################
-- ##  008_recibos_indice_por_usuario.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5B · 008: unicidad de recibos por usuario
--
-- El índice único parcial de 005 era solo sobre movimiento_id. Un usuario que
-- intentaba asociar un recibo al movimiento de otro recibía 23505 (clave
-- duplicada) en lugar de 23503 (llave foránea): la unicidad se evalúa al
-- insertar la fila, antes que la llave foránea, y el código de error le
-- revelaba que ese movimiento existe y tiene un recibo activo.
--
-- Con usuario_id en el índice, la fila de otro usuario nunca choca con la del
-- dueño y el rechazo lo da la llave foránea compuesta. Para el dueño la regla
-- no cambia: un recibo activo por movimiento.
--
-- Repetible: se puede ejecutar después de la 005 nueva o de la anterior.
-- =============================================================================

begin;

drop index if exists public.recibos_movimiento_activo_key;

create unique index if not exists recibos_usuario_movimiento_activo_key
  on public.recibos (usuario_id, movimiento_id)
  where eliminado_en is null;

commit;


-- #############################################################################
-- ##  009_sincronizacion_y_cuenta.sql
-- #############################################################################

-- =============================================================================
-- MisLukas · Fase 5C · 009: sincronización y eliminación de la cuenta
--
-- 1. La última escritura gana y la eliminación prevalece, también en el
--    servidor (docs/06 §6.6.3).
-- 2. Política de delete en el bucket recibos: el usuario borra sus archivos
--    antes de eliminar su cuenta.
-- 3. eliminar_mi_cuenta(): borra al usuario que llama y, en cascada, todos sus
--    datos (docs/08 §8.9.4, Ley 1581).
--
-- Repetible: se puede ejecutar más de una vez.
-- =============================================================================

begin;

-- 1. Última escritura gana ----------------------------------------------------
--
-- La app envía primero sus cambios y después recibe (docs/06 §6.6.2). Sin
-- este trigger, un celular que estuvo sin conexión pisaría en el servidor una
-- edición más reciente hecha en otro dispositivo, y ese otro dispositivo
-- recibiría después la versión vieja.
--
-- Devolver null en un trigger BEFORE UPDATE deja la fila como estaba, también
-- en el upsert de PostgREST (insert ... on conflict do update): la solicitud
-- responde bien y la app recibe en el pull la versión que quedó.
--
-- La comparación usa actualizado_en, que es la hora del dispositivo que
-- escribió (limitación conocida, docs/06 §6.6.3).
create or replace function public.conservar_ultima_escritura()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  -- La eliminación prevalece: un registro eliminado no revive ni cambia.
  if old.eliminado_en is not null then
    return null;
  end if;
  -- Una eliminación se acepta aunque sea más vieja que la última edición.
  if new.eliminado_en is not null then
    return new;
  end if;
  -- Una versión más vieja que la guardada no la reemplaza.
  if new.actualizado_en < old.actualizado_en then
    return null;
  end if;
  return new;
end;
$$;

revoke execute on function public.conservar_ultima_escritura() from public, anon, authenticated;

-- Los triggers del mismo evento se ejecutan en orden alfabético: el prefijo
-- "0" hace que este vaya antes que los de 5B.
create or replace trigger categorias_0_conservar_ultima_escritura
  before update on public.categorias
  for each row execute function public.conservar_ultima_escritura();

create or replace trigger movimientos_0_conservar_ultima_escritura
  before update on public.movimientos
  for each row execute function public.conservar_ultima_escritura();

create or replace trigger presupuestos_0_conservar_ultima_escritura
  before update on public.presupuestos
  for each row execute function public.conservar_ultima_escritura();

create or replace trigger recibos_0_conservar_ultima_escritura
  before update on public.recibos
  for each row execute function public.conservar_ultima_escritura();

-- 2. Borrar archivos propios en Storage --------------------------------------
--
-- Supabase no permite borrar archivos de Storage con SQL: la app los borra
-- con la API de Storage antes de llamar a eliminar_mi_cuenta(). Misma
-- condición que las políticas de 007: carpeta propia y sin subcarpetas.

drop policy if exists recibos_storage_delete_propios on storage.objects;
create policy recibos_storage_delete_propios on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'recibos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and array_length(storage.foldername(name), 1) = 1
  );

-- 3. Eliminar la cuenta ------------------------------------------------------
--
-- SECURITY DEFINER: authenticated no tiene permisos sobre auth.users. Solo
-- borra al usuario del token (auth.uid()); no recibe parámetros. El cascade
-- de las llaves foráneas borra perfiles, movimientos, presupuestos, recibos y
-- categorías personalizadas, y las sesiones del usuario en auth.
--
-- Equivalente en el servidor de pedir la contraseña: exige que el token venga
-- de una verificación con contraseña de hace menos de 5 minutos (claim amr del
-- JWT, que la app renueva con signInWithPassword justo antes).
--
-- Los errores usan el código P0001 con una pista (hint) fija para que la app
-- los distinga sin leer el mensaje.
create or replace function public.eliminar_mi_cuenta()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_password_at bigint;
begin
  if v_uid is null then
    raise exception 'Sin sesión' using errcode = '42501';
  end if;

  select max((m ->> 'timestamp')::bigint) into v_password_at
  from jsonb_array_elements(coalesce(auth.jwt() -> 'amr', '[]'::jsonb)) as m
  where m ->> 'method' = 'password';

  if v_password_at is null
     or v_password_at < extract(epoch from now())::bigint - 300 then
    raise exception 'Hay que verificar la contraseña de nuevo'
      using errcode = 'P0001', hint = 'reautenticacion';
  end if;

  -- Sin archivos huérfanos: deben borrarse antes con la API de Storage.
  if exists (
    select 1 from storage.objects o
    where o.bucket_id = 'recibos'
      and (storage.foldername(o.name))[1] = v_uid::text
  ) then
    raise exception 'Quedan archivos del usuario en Storage'
      using errcode = 'P0001', hint = 'archivos_pendientes';
  end if;

  delete from auth.users where id = v_uid;
end;
$$;

revoke execute on function public.eliminar_mi_cuenta() from public, anon;
grant execute on function public.eliminar_mi_cuenta() to authenticated;

commit;
