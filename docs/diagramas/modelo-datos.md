# Anexo C — Modelo de Datos

## C.1 Diagrama entidad-relación

```mermaid
erDiagram
    ORGANIZACION ||--o{ USUARIO : emplea
    ORGANIZACION ||--o{ LEAD : posee
    ORGANIZACION ||--o{ REGLA_ENRUTAMIENTO : define
    ORGANIZACION ||--o{ RUBRICA_SCORING : versiona
    USUARIO ||--o{ LEAD : "asignado a"
    USUARIO ||--o{ INTERACCION : registra
    USUARIO ||--o{ LOG_AUDITORIA : produce
    USUARIO ||--o{ EXPORTACION : ejecuta
    LEAD ||--o{ INTERACCION : acumula
    LEAD ||--o{ ADJUNTO : contiene
    LEAD ||--o{ CALIFICACION_IA : recibe
    LEAD ||--o{ EVENTO_SLA : genera
    LEAD ||--o{ CONSENTIMIENTO : registra
    LEAD }o--|| ORIGEN_CAMPANA : proviene
    RUBRICA_SCORING ||--o{ CALIFICACION_IA : "aplica en"

    ORGANIZACION {
        uuid id PK
        text nombre
        text plan
        jsonb configuracion
        timestamptz creado_en
        timestamptz archivado_en "nullable"
    }

    USUARIO {
        uuid id PK
        uuid organizacion_id FK "clave de RLS"
        citext email UK
        text nombre
        text rol "admin|gerente|comercial|marketing|lectura"
        boolean mfa_activo
        text[] territorios
        text[] sectores
        int capacidad_leads "carga máxima simultánea"
        boolean disponible
        timestamptz ultimo_acceso
        timestamptz desactivado_en "nullable"
    }

    LEAD {
        uuid id PK
        uuid organizacion_id FK "clave de RLS"
        uuid asignado_a FK "nullable"
        uuid origen_campana_id FK
        citext email_normalizado
        text telefono_e164
        text nombre
        text empresa
        text empresa_canonica "indexada con gin_trgm_ops"
        text cargo
        text mensaje "saneado con DOMPurify"
        text estado "enum de 12 valores"
        int score "0-100, nullable"
        text categoria "caliente|tibio|frio|descartado"
        boolean revision_duplicado
        uuid duplicado_de FK "nullable, autorreferencia"
        jsonb metadatos_campana "UTM, referrer, device"
        inet ip_origen
        timestamptz creado_en
        timestamptz asignado_en
        timestamptz primer_contacto_en "nullable"
        timestamptz cerrado_en "nullable"
        timestamptz purgar_despues_de "política de retención"
        timestamptz anonimizado_en "nullable"
    }

    CALIFICACION_IA {
        uuid id PK
        uuid lead_id FK
        uuid rubrica_id FK
        int score "0-100"
        text categoria
        text resumen "máx. 500 caracteres"
        jsonb senales_positivas
        jsonb senales_negativas
        text accion_recomendada
        numeric confianza "0.00-1.00"
        text modelo "claude-haiku-4-5"
        int tokens_entrada
        int tokens_entrada_cacheados
        int tokens_salida
        numeric costo_usd
        int intentos
        timestamptz creado_en
    }

    RUBRICA_SCORING {
        uuid id PK
        uuid organizacion_id FK
        int version
        text contenido "prompt de sistema"
        jsonb esquema_salida "JSON Schema"
        boolean activa
        numeric precision_medida "KPI K4"
        timestamptz creado_en
    }

    INTERACCION {
        uuid id PK
        uuid lead_id FK
        uuid usuario_id FK
        text tipo "llamada|email|whatsapp|reunion|nota|sistema"
        text contenido
        text resultado "contactado|sin_respuesta|reagendado"
        timestamptz ocurrido_en
        timestamptz creado_en
    }

    EVENTO_SLA {
        uuid id PK
        uuid lead_id FK
        text tipo "iniciado|cumplido|vencido|escalado|reasignado"
        interval tiempo_transcurrido
        interval sla_objetivo
        uuid usuario_origen FK "nullable"
        uuid usuario_destino FK "nullable"
        timestamptz creado_en
    }

    CONSENTIMIENTO {
        uuid id PK
        uuid lead_id FK
        text finalidad
        text texto_legal_version
        text canal "formulario|webhook|csv|api"
        inet ip_origen
        timestamptz otorgado_en
        timestamptz revocado_en "nullable"
    }

    ORIGEN_CAMPANA {
        uuid id PK
        uuid organizacion_id FK
        text canal "meta|google|organico|feria|referido|api"
        text campana
        text conjunto_anuncios
        text anuncio
        numeric inversion_mes "para calcular CPL"
        timestamptz creado_en
    }

    REGLA_ENRUTAMIENTO {
        uuid id PK
        uuid organizacion_id FK
        int prioridad
        jsonb condiciones "territorio, sector, score, canal"
        text estrategia "round_robin|menor_carga|usuario_fijo"
        uuid usuario_destino FK "nullable"
        boolean activa
        timestamptz creado_en
    }

    ADJUNTO {
        uuid id PK
        uuid lead_id FK
        uuid subido_por FK
        text nombre_archivo
        text ruta_storage
        text mime_type
        bigint tamano_bytes
        timestamptz creado_en
    }

    EXPORTACION {
        uuid id PK
        uuid organizacion_id FK
        uuid usuario_id FK
        jsonb filtros_aplicados
        int registros_exportados
        text marca_agua "identificador único rastreable"
        inet ip
        timestamptz creado_en
    }

    LOG_AUDITORIA {
        bigserial id PK
        uuid organizacion_id
        uuid usuario_id FK "nullable para acciones de sistema"
        text accion "SELECT|INSERT|UPDATE|DELETE|EXPORT|LOGIN"
        text tabla
        uuid registro_id "nullable"
        jsonb diferencia "antes/después"
        inet ip
        text user_agent
        timestamptz creado_en
    }
```

## C.2 Decisiones de modelado y su justificación

| Decisión | Justificación |
|---|---|
| **`organizacion_id` en toda tabla con datos de negocio** | Es la columna sobre la que operan las políticas RLS. Sin ella, el aislamiento multi-tenant no puede imponerse en el motor y queda a merced de que ningún endpoint olvide su filtro (vulnerabilidad V1). |
| **`CALIFICACION_IA` como tabla separada, con relación 1:N desde `LEAD`** | Permite conservar el historial completo de calificaciones cuando cambia la rúbrica o el modelo. Sin esto, medir el KPI K4 (precisión del scoring) y comparar versiones de rúbrica sería imposible: cada nueva calificación borraría la evidencia de la anterior. |
| **`RUBRICA_SCORING` versionada con `precision_medida`** | La rúbrica es lógica de negocio que el Product Owner edita sin desplegar código. Versionarla permite A/B entre versiones y revertir si una nueva empeora la precisión. |
| **`empresa_canonica` separada de `empresa`, con índice GIN `gin_trgm_ops`** | `empresa` conserva lo que escribió el prospecto («Transportes del Sur S.A.C.»); `empresa_canonica` guarda la forma normalizada («transportes del sur») sobre la que opera la similitud de trigramas. Separarlas evita destruir el dato original y hace que la deduplicación sea indexable. |
| **`CONSENTIMIENTO` como tabla propia con `texto_legal_version`** | La Ley N.º 29733 exige poder acreditar *qué* aceptó el titular y *cuándo*. Si el texto legal cambia, los consentimientos anteriores siguen refiriéndose a su versión. Un booleano `acepto_terminos` en `LEAD` no es acreditable. |
| **`purgar_despues_de` como columna calculada en `LEAD`** | La política de retención la ejecuta una tarea programada que consulta esta columna. El cumplimiento se ejecuta; no depende de que alguien recuerde purgar (vulnerabilidad V8). |
| **`anonimizado_en` en lugar de borrado físico** | Permite conservar métricas agregadas históricas (conversión, CPL) sin conservar datos personales. Se anulan `nombre`, `email_normalizado`, `telefono_e164`, `mensaje` e `ip_origen`, y se preservan `score`, `categoria`, `estado` y las fechas. |
| **`LOG_AUDITORIA` con `bigserial` y sin permisos de `UPDATE`/`DELETE`** | La inmutabilidad se impone por permisos de rol en PostgreSQL, no por convención del código. Un `bigserial` (no UUID) porque es una tabla de alto volumen donde el orden de inserción importa y el índice secuencial es más compacto. |
| **`EXPORTACION` con `marca_agua`** | Cada exportación lleva un identificador único que se incorpora como columna al CSV. Si una base aparece filtrada, es rastreable hasta quién la descargó y cuándo (vulnerabilidad V7). |
| **`duplicado_de` como autorreferencia nullable** | Un lead fusionado no se borra: apunta al lead principal. Esto permite auditar la deduplicación y revertirla si una fusión fue incorrecta. |
| **`metadatos_campana` como JSONB** | Los parámetros de campaña varían por plataforma y cambian con el tiempo (Meta y Google no envían los mismos campos, y los modifican). JSONB evita migraciones de esquema por cada cambio de un tercero, sin renunciar a la indexación con GIN. |

## C.3 Índices principales

| Tabla | Índice | Tipo | Propósito |
|---|---|---|---|
| `lead` | `(organizacion_id, email_normalizado)` | UNIQUE | Deduplicación determinista fase 1 |
| `lead` | `(organizacion_id, telefono_e164)` | UNIQUE WHERE telefono IS NOT NULL | Deduplicación determinista fase 1 |
| `lead` | `empresa_canonica` | GIN (`gin_trgm_ops`) | Deduplicación semántica fase 2 |
| `lead` | `(organizacion_id, estado, creado_en DESC)` | B-tree | Consulta principal del pipeline kanban |
| `lead` | `(asignado_a, estado) WHERE cerrado_en IS NULL` | B-tree parcial | Carga de trabajo por ejecutivo (enrutamiento) |
| `lead` | `(organizacion_id, score DESC) WHERE estado = 'asignado'` | B-tree parcial | Priorización por valor |
| `lead` | `purgar_despues_de WHERE anonimizado_en IS NULL` | B-tree parcial | Tarea de retención |
| `lead` | `metadatos_campana` | GIN | Filtros de atribución de marketing |
| `interaccion` | `(lead_id, ocurrido_en DESC)` | B-tree | Historial en la ficha del lead |
| `evento_sla` | `(lead_id, creado_en)` | B-tree | Cálculo del KPI K7 |
| `log_auditoria` | `(organizacion_id, creado_en DESC)` | B-tree | Consulta de auditoría |
| `log_auditoria` | `(usuario_id, accion, creado_en DESC)` | B-tree | Investigación de un usuario concreto |

Los índices parciales (`WHERE ...`) son una decisión deliberada de costo: indexan solo las filas que las consultas calientes realmente tocan, lo que mantiene el índice pequeño y acelera tanto la lectura como la escritura. Con la proyección de ~2.1 GB a 24 meses, esto mantiene el plan Pro de USD 25/mes holgadamente suficiente.

## C.4 Proyección de crecimiento

| Horizonte | Leads | Interacciones | Calificaciones | Auditoría | Tamaño estimado |
|---|---:|---:|---:|---:|---:|
| Migración inicial | 35,600 | 0 | 0 | 0 | 48 MB |
| 6 meses | 53,600 | 94,000 | 54,000 | 620,000 | 480 MB |
| 12 meses | 71,600 | 198,000 | 108,000 | 1,310,000 | 1.0 GB |
| 24 meses | 107,600 | 412,000 | 216,000 | 2,740,000 | 2.1 GB |

El plan Supabase Pro incluye 8 GB. La proyección a 24 meses usa el 26 % de esa capacidad. Las dos tablas de mayor crecimiento son `log_auditoria` (retención de 12 meses, purgada automáticamente) y `calificacion_ia`, ambas contempladas en la política de retención.
