-- ════════════════════════════════════════════════════════════════════════════
--  Anexo F — Políticas Row Level Security (PostgreSQL 16 / Supabase)
--  LeadSpark Hub
--
--  PROPÓSITO
--  Imponer el aislamiento multi-tenant EN EL MOTOR DE BASE DE DATOS y no en el
--  código de aplicación. Mitiga la vulnerabilidad V1 (fuga de leads entre
--  organizaciones por IDOR o por un filtro olvidado en una consulta).
--
--  PRINCIPIO
--  El fallo más frecuente en aplicaciones SaaS multi-tenant es olvidar
--  `WHERE organizacion_id = ...` en algún endpoint. Con RLS activo, ese olvido
--  es inofensivo: PostgreSQL evalúa la política en CADA consulta, leyendo el
--  claim del JWT firmado por Supabase Auth. Un bug en el backend no puede
--  sortearla.
--
--  ADVERTENCIA CRÍTICA
--  La clave `service_role` de Supabase OMITE todas las políticas RLS. Debe
--  usarse exclusivamente en trabajos de sistema (jobs de Inngest) y JAMÁS en
--  código que atienda una petición de usuario. El job 1 de ci.yml verifica
--  automáticamente que no se use fuera de src/jobs/.
-- ════════════════════════════════════════════════════════════════════════════

-- ─────────────────────────────────────────────────────────────────────────────
--  0. Extensiones requeridas
-- ─────────────────────────────────────────────────────────────────────────────
create extension if not exists "pgcrypto";   -- gen_random_uuid, cifrado de columna
create extension if not exists "pg_trgm";    -- deduplicación semántica (similarity)
create extension if not exists "citext";     -- correos sin distinción de mayúsculas


-- ─────────────────────────────────────────────────────────────────────────────
--  1. Funciones auxiliares — leen el contexto del JWT
--
--  STABLE permite a PostgreSQL cachear el resultado dentro de la misma
--  consulta, de modo que la política no se reevalúa fila por fila.
--  SECURITY DEFINER + search_path fijo evita que un usuario pueda sustituir
--  estas funciones por otras propias.
-- ─────────────────────────────────────────────────────────────────────────────

create or replace function auth.organizacion_id()
returns uuid
language sql stable security definer
set search_path = public, pg_temp
as $$
  select nullif(
    current_setting('request.jwt.claims', true)::jsonb ->> 'organizacion_id',
    ''
  )::uuid;
$$;

comment on function auth.organizacion_id() is
  'Devuelve el organizacion_id del JWT actual. Es la columna sobre la que opera todo el aislamiento multi-tenant.';


create or replace function auth.rol()
returns text
language sql stable security definer
set search_path = public, pg_temp
as $$
  select coalesce(
    current_setting('request.jwt.claims', true)::jsonb ->> 'rol',
    'ninguno'
  );
$$;

comment on function auth.rol() is
  'Rol del usuario actual: admin | gerente | comercial | marketing | lectura | ninguno.';


create or replace function auth.es_gestor()
returns boolean
language sql stable security definer
set search_path = public, pg_temp
as $$
  select auth.rol() in ('admin', 'gerente');
$$;


-- ─────────────────────────────────────────────────────────────────────────────
--  2. Activación de RLS en todas las tablas de negocio
--
--  FORCE ROW LEVEL SECURITY aplica las políticas incluso al PROPIETARIO de la
--  tabla. Sin FORCE, el owner las omite — un detalle que convierte una
--  protección aparente en ninguna protección.
-- ─────────────────────────────────────────────────────────────────────────────

alter table public.organizacion        enable row level security;
alter table public.usuario             enable row level security;
alter table public.lead                enable row level security;
alter table public.calificacion_ia     enable row level security;
alter table public.rubrica_scoring     enable row level security;
alter table public.interaccion         enable row level security;
alter table public.evento_sla          enable row level security;
alter table public.consentimiento      enable row level security;
alter table public.origen_campana      enable row level security;
alter table public.regla_enrutamiento  enable row level security;
alter table public.adjunto             enable row level security;
alter table public.exportacion         enable row level security;
alter table public.log_auditoria       enable row level security;

alter table public.lead                force row level security;
alter table public.calificacion_ia     force row level security;
alter table public.interaccion         force row level security;
alter table public.consentimiento      force row level security;
alter table public.log_auditoria       force row level security;


-- ─────────────────────────────────────────────────────────────────────────────
--  3. ORGANIZACION — un usuario solo ve su propia organización
-- ─────────────────────────────────────────────────────────────────────────────

create policy "org_select_propia"
  on public.organizacion for select
  using (id = auth.organizacion_id());

create policy "org_update_solo_admin"
  on public.organizacion for update
  using (id = auth.organizacion_id() and auth.rol() = 'admin')
  with check (id = auth.organizacion_id());

-- No hay política de INSERT ni DELETE: crear o eliminar organizaciones es una
-- operación de sistema que solo puede ejecutar service_role desde un job.


-- ─────────────────────────────────────────────────────────────────────────────
--  4. USUARIO
-- ─────────────────────────────────────────────────────────────────────────────

create policy "usuario_select_misma_org"
  on public.usuario for select
  using (organizacion_id = auth.organizacion_id());

create policy "usuario_insert_solo_admin"
  on public.usuario for insert
  with check (
    organizacion_id = auth.organizacion_id()
    and auth.rol() = 'admin'
  );

-- Un usuario puede editar su propio perfil; solo un admin puede editar a otros.
create policy "usuario_update_propio_o_admin"
  on public.usuario for update
  using (
    organizacion_id = auth.organizacion_id()
    and (id = auth.uid() or auth.rol() = 'admin')
  )
  with check (organizacion_id = auth.organizacion_id());

-- Los usuarios no se eliminan: se desactivan (desactivado_en).
-- Eliminar rompería la integridad referencial del log de auditoría.


-- ─────────────────────────────────────────────────────────────────────────────
--  5. LEAD — la tabla crítica
--
--  Dos niveles de aislamiento:
--    a) Entre organizaciones (siempre).
--    b) Dentro de la organización: el rol `comercial` solo ve su cartera.
-- ─────────────────────────────────────────────────────────────────────────────

create policy "lead_select_segun_rol"
  on public.lead for select
  using (
    organizacion_id = auth.organizacion_id()
    and (
      -- admin, gerente, marketing y lectura ven toda la organización
      auth.rol() in ('admin', 'gerente', 'marketing', 'lectura')
      -- el comercial ve solo lo asignado a él, más lo aún sin asignar
      or (auth.rol() = 'comercial' and (asignado_a = auth.uid() or asignado_a is null))
    )
  );

create policy "lead_insert_misma_org"
  on public.lead for insert
  with check (
    organizacion_id = auth.organizacion_id()
    and auth.rol() in ('admin', 'gerente', 'comercial', 'marketing')
  );

create policy "lead_update_segun_rol"
  on public.lead for update
  using (
    organizacion_id = auth.organizacion_id()
    and (
      auth.es_gestor()
      or (auth.rol() = 'comercial' and asignado_a = auth.uid())
    )
  )
  with check (
    -- Impide mover un lead a otra organización mediante un UPDATE.
    organizacion_id = auth.organizacion_id()
  );

-- Solo admin y gerente pueden eliminar. En la práctica no se elimina:
-- la política de retención anonimiza (ver sección 12).
create policy "lead_delete_solo_gestores"
  on public.lead for delete
  using (
    organizacion_id = auth.organizacion_id()
    and auth.es_gestor()
  );


-- ─────────────────────────────────────────────────────────────────────────────
--  6. CALIFICACION_IA — hereda la visibilidad del lead
--
--  La política se expresa como EXISTS sobre `lead`, de modo que el aislamiento
--  se define UNA sola vez y no puede divergir entre tablas relacionadas.
-- ─────────────────────────────────────────────────────────────────────────────

create policy "calificacion_select_via_lead"
  on public.calificacion_ia for select
  using (
    exists (
      select 1 from public.lead l
      where l.id = calificacion_ia.lead_id
        and l.organizacion_id = auth.organizacion_id()
    )
  );

-- La calificación la escribe exclusivamente el job de Inngest con service_role.
-- Ningún usuario puede insertar ni modificar un score manualmente: eso
-- corrompería el KPI K4 (precisión del scoring) y abriría una vía para
-- manipular la priorización comercial.


-- ─────────────────────────────────────────────────────────────────────────────
--  7. RUBRICA_SCORING — lógica de negocio editable por el Product Owner
-- ─────────────────────────────────────────────────────────────────────────────

create policy "rubrica_select_misma_org"
  on public.rubrica_scoring for select
  using (organizacion_id = auth.organizacion_id());

create policy "rubrica_insert_solo_gestores"
  on public.rubrica_scoring for insert
  with check (
    organizacion_id = auth.organizacion_id()
    and auth.es_gestor()
  );

-- Las rúbricas son inmutables una vez creadas: para cambiarlas se crea una
-- versión nueva. Esto preserva la trazabilidad de con qué criterio se
-- calificó cada lead histórico.


-- ─────────────────────────────────────────────────────────────────────────────
--  8. INTERACCION
-- ─────────────────────────────────────────────────────────────────────────────

create policy "interaccion_select_via_lead"
  on public.interaccion for select
  using (
    exists (
      select 1 from public.lead l
      where l.id = interaccion.lead_id
        and l.organizacion_id = auth.organizacion_id()
        and (
          auth.rol() in ('admin', 'gerente', 'marketing', 'lectura')
          or (auth.rol() = 'comercial' and l.asignado_a = auth.uid())
        )
    )
  );

create policy "interaccion_insert_propia"
  on public.interaccion for insert
  with check (
    usuario_id = auth.uid()
    and exists (
      select 1 from public.lead l
      where l.id = interaccion.lead_id
        and l.organizacion_id = auth.organizacion_id()
    )
  );

-- Las interacciones no se editan ni se eliminan: son el registro histórico
-- de lo que ocurrió. Permitir su edición destruiría la trazabilidad que el
-- proyecto existe para crear.


-- ─────────────────────────────────────────────────────────────────────────────
--  9. CONSENTIMIENTO — requisito de la Ley N.º 29733
-- ─────────────────────────────────────────────────────────────────────────────

create policy "consentimiento_select_via_lead"
  on public.consentimiento for select
  using (
    exists (
      select 1 from public.lead l
      where l.id = consentimiento.lead_id
        and l.organizacion_id = auth.organizacion_id()
    )
  );

-- Un consentimiento nunca se modifica ni se elimina: se revoca
-- (UPDATE sobre revocado_en), y esa operación la realiza el portal ARCO
-- mediante un job con service_role tras verificar la identidad del titular.
-- Un UPDATE libre permitiría a un usuario interno "crear" consentimientos
-- retroactivos, que es exactamente lo que la norma busca impedir.


-- ─────────────────────────────────────────────────────────────────────────────
--  10. EXPORTACION — mitigación de V7 (exfiltración masiva)
-- ─────────────────────────────────────────────────────────────────────────────

create policy "exportacion_select_propia_o_gestor"
  on public.exportacion for select
  using (
    organizacion_id = auth.organizacion_id()
    and (usuario_id = auth.uid() or auth.es_gestor())
  );

create policy "exportacion_insert_registra_actor"
  on public.exportacion for insert
  with check (
    organizacion_id = auth.organizacion_id()
    and usuario_id = auth.uid()   -- no se puede registrar una exportación en nombre de otro
    and auth.rol() in ('admin', 'gerente', 'comercial')
  );

-- El registro de exportaciones es inmutable: sin UPDATE ni DELETE.


-- ─────────────────────────────────────────────────────────────────────────────
--  11. LOG_AUDITORIA — inmutabilidad impuesta por permisos, no por convención
-- ─────────────────────────────────────────────────────────────────────────────

create policy "auditoria_select_solo_gestores"
  on public.log_auditoria for select
  using (
    organizacion_id = auth.organizacion_id()
    and auth.es_gestor()
  );

-- No existe política de INSERT para usuarios: los registros los escribe un
-- trigger SECURITY DEFINER (sección 13). No existen políticas de UPDATE ni
-- DELETE en absoluto — y además los permisos se revocan explícitamente:

revoke update, delete on public.log_auditoria from authenticated, anon;
revoke update, delete on public.log_auditoria from public;

comment on table public.log_auditoria is
  'Registro inmutable. UPDATE y DELETE revocados a nivel de permisos, no solo de política. El ítem 10.2 del checklist de pre-lanzamiento verifica que un intento explícito falla.';


-- ─────────────────────────────────────────────────────────────────────────────
--  12. Tablas de configuración — lectura amplia, escritura restringida
-- ─────────────────────────────────────────────────────────────────────────────

create policy "campana_select_misma_org"
  on public.origen_campana for select
  using (organizacion_id = auth.organizacion_id());

create policy "campana_escritura_marketing"
  on public.origen_campana for all
  using (
    organizacion_id = auth.organizacion_id()
    and auth.rol() in ('admin', 'gerente', 'marketing')
  )
  with check (organizacion_id = auth.organizacion_id());

create policy "regla_select_misma_org"
  on public.regla_enrutamiento for select
  using (organizacion_id = auth.organizacion_id());

create policy "regla_escritura_gestores"
  on public.regla_enrutamiento for all
  using (
    organizacion_id = auth.organizacion_id()
    and auth.es_gestor()
  )
  with check (organizacion_id = auth.organizacion_id());

create policy "adjunto_select_via_lead"
  on public.adjunto for select
  using (
    exists (
      select 1 from public.lead l
      where l.id = adjunto.lead_id
        and l.organizacion_id = auth.organizacion_id()
    )
  );

create policy "adjunto_insert_via_lead"
  on public.adjunto for insert
  with check (
    subido_por = auth.uid()
    and exists (
      select 1 from public.lead l
      where l.id = adjunto.lead_id
        and l.organizacion_id = auth.organizacion_id()
    )
  );

create policy "evento_sla_select_via_lead"
  on public.evento_sla for select
  using (
    exists (
      select 1 from public.lead l
      where l.id = evento_sla.lead_id
        and l.organizacion_id = auth.organizacion_id()
    )
  );


-- ─────────────────────────────────────────────────────────────────────────────
--  13. Trigger de auditoría
--
--  SECURITY DEFINER permite escribir en log_auditoria aunque el usuario no
--  tenga permiso directo de INSERT sobre esa tabla. Es la única vía de
--  escritura, lo que garantiza que ningún registro de auditoría puede
--  fabricarse desde la aplicación.
-- ─────────────────────────────────────────────────────────────────────────────

create or replace function public.fn_auditar()
returns trigger
language plpgsql security definer
set search_path = public, pg_temp
as $$
declare
  v_org uuid;
  v_dif jsonb;
begin
  v_org := coalesce(
    auth.organizacion_id(),
    (case when tg_op = 'DELETE' then old.organizacion_id else new.organizacion_id end)
  );

  v_dif := case tg_op
    when 'INSERT' then jsonb_build_object('despues', to_jsonb(new))
    when 'DELETE' then jsonb_build_object('antes',   to_jsonb(old))
    else jsonb_build_object('antes', to_jsonb(old), 'despues', to_jsonb(new))
  end;

  insert into public.log_auditoria
    (organizacion_id, usuario_id, accion, tabla, registro_id, diferencia, ip, creado_en)
  values (
    v_org,
    auth.uid(),
    tg_op,
    tg_table_name,
    case when tg_op = 'DELETE' then old.id else new.id end,
    v_dif,
    nullif(current_setting('request.headers', true)::jsonb ->> 'x-forwarded-for', '')::inet,
    now()
  );

  return case when tg_op = 'DELETE' then old else new end;
end;
$$;

-- Se audita toda tabla que contenga datos personales o decisiones comerciales.
create trigger trg_auditar_lead
  after insert or update or delete on public.lead
  for each row execute function public.fn_auditar();

create trigger trg_auditar_consentimiento
  after insert or update on public.consentimiento
  for each row execute function public.fn_auditar();

create trigger trg_auditar_usuario
  after insert or update on public.usuario
  for each row execute function public.fn_auditar();

create trigger trg_auditar_exportacion
  after insert on public.exportacion
  for each row execute function public.fn_auditar();


-- ─────────────────────────────────────────────────────────────────────────────
--  14. Permisos del rol de aplicación
--
--  Mitigación de V2: aunque una inyección SQL llegara a ejecutarse, el rol
--  carece de los permisos necesarios para destruir o alterar el esquema.
-- ─────────────────────────────────────────────────────────────────────────────

revoke all on schema public from public;
grant usage on schema public to authenticated, anon;

grant select, insert, update, delete on all tables in schema public to authenticated;
revoke update, delete on public.log_auditoria  from authenticated;
revoke update, delete on public.exportacion    from authenticated;
revoke update, delete on public.interaccion    from authenticated;

-- El rol anónimo solo puede insertar leads (endpoint público de ingesta) y
-- registrar el consentimiento asociado. Nada más.
grant insert on public.lead           to anon;
grant insert on public.consentimiento to anon;

-- El rol de aplicación NO puede alterar el esquema.
-- Estos permisos no se otorgan en ningún momento: DROP, TRUNCATE, ALTER,
-- CREATE. Las migraciones se ejecutan con una credencial distinta, usada
-- exclusivamente por el pipeline de CI/CD.


-- ─────────────────────────────────────────────────────────────────────────────
--  15. Verificación automatizada — ejecutada por `pnpm db:verify-rls`
--
--  Este bloque corre en el pipeline tras cada migración, en staging y en
--  producción. Una migración puede recrear una tabla y dejarla sin RLS: esa
--  sería una regresión silenciosa de V1, y es exactamente lo que detecta.
-- ─────────────────────────────────────────────────────────────────────────────

do $$
declare
  v_sin_rls text[];
  v_sin_politica text[];
begin
  -- a) Tablas de negocio sin RLS activo
  select array_agg(tablename)
    into v_sin_rls
  from pg_tables
  where schemaname = 'public'
    and rowsecurity = false
    and tablename not in ('migraciones', 'schema_migrations');

  if v_sin_rls is not null then
    raise exception 'FALLO DE SEGURIDAD (V1): tablas sin RLS activo: %', v_sin_rls;
  end if;

  -- b) Tablas con RLS activo pero sin ninguna política
  --    (peor que no tener RLS: deniega todo y el fallo pasa por un bug funcional)
  select array_agg(t.tablename)
    into v_sin_politica
  from pg_tables t
  where t.schemaname = 'public'
    and t.rowsecurity = true
    and not exists (
      select 1 from pg_policies p
      where p.schemaname = 'public' and p.tablename = t.tablename
    );

  if v_sin_politica is not null then
    raise exception 'FALLO DE SEGURIDAD: tablas con RLS activo y sin políticas: %', v_sin_politica;
  end if;

  raise notice '✅ Verificación RLS correcta: todas las tablas protegidas y con políticas.';
end $$;


-- ─────────────────────────────────────────────────────────────────────────────
--  16. Prueba de aislamiento multi-tenant
--
--  Esta prueba es el criterio de aceptación 4.2 del checklist y el job
--  `test:rls-isolation` del pipeline de CI. Si devuelve algo distinto de cero
--  filas, el build falla y el PR no puede fusionarse.
-- ─────────────────────────────────────────────────────────────────────────────

/*
  -- Simula una sesión autenticada como usuario de la ORGANIZACIÓN A
  set local role authenticated;
  set local request.jwt.claims = '{
    "sub": "11111111-1111-1111-1111-111111111111",
    "organizacion_id": "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
    "rol": "gerente"
  }';

  -- Intenta leer un lead que pertenece a la ORGANIZACIÓN B.
  -- RESULTADO ESPERADO: 0 filas.
  select count(*) as debe_ser_cero
  from public.lead
  where organizacion_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';

  -- Intenta leerlo por su identificador directo (ataque IDOR).
  -- RESULTADO ESPERADO: 0 filas.
  select count(*) as debe_ser_cero
  from public.lead
  where id = '99999999-9999-9999-9999-999999999999';  -- lead conocido de la org B

  -- Intenta moverlo a la organización A mediante UPDATE.
  -- RESULTADO ESPERADO: 0 filas afectadas.
  update public.lead
     set organizacion_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
   where id = '99999999-9999-9999-9999-999999999999';

  -- Intenta alterar el log de auditoría.
  -- RESULTADO ESPERADO: error de permiso denegado.
  delete from public.log_auditoria where id = 1;
*/
