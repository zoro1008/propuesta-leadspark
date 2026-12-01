# Anexo A — Diagrama de Arquitectura

## A.1 Arquitectura general del sistema

```mermaid
graph TB
    subgraph EXT["🌐 Orígenes de leads"]
        W[Widget de formulario<br/>embebible]
        M[Meta Lead Ads<br/>webhook]
        G[Google Ads<br/>webhook]
        C[Carga CSV<br/>masiva]
        A[API pública<br/>para socios]
    end

    subgraph EDGE["🛡️ Borde — Cloudflare"]
        WAF[WAF + Anti-DDoS<br/>TLS 1.3 · HSTS]
        TS[Turnstile<br/>CAPTCHA sin fricción]
        RL[Rate Limiting<br/>Upstash Redis]
    end

    subgraph VERCEL["▲ Vercel — Next.js 15"]
        subgraph FE["Frontend · React Server Components"]
            UI1[Pipeline kanban]
            UI2[Tablero de KPIs]
            UI3[Analítica de marketing]
            UI4[Administración y reglas]
            UI5[Portal ARCO público]
        end
        subgraph BE["API · Route Handlers"]
            ING["POST /api/v1/leads<br/>Ingesta + normalización"]
            CRUD["/api/v1/leads/*<br/>Operaciones de pipeline"]
            RPT["/api/v1/reports/*<br/>Analítica"]
            WH["/api/v1/webhooks/*<br/>Receptores externos"]
            EXP["/api/v1/export<br/>con cuota y auditoría"]
        end
        subgraph DOM["Dominio · TypeScript puro, sin framework"]
            NORM[Normalizador<br/>E.164 · email · empresa]
            DEDUP[Deduplicador<br/>exacto + pg_trgm]
            ROUTE[Motor de reglas<br/>de enrutamiento]
            SLA[Calculador de SLA]
            SCORE[Orquestador<br/>de calificación]
        end
    end

    subgraph ASYNC["⚙️ Inngest — Trabajos asíncronos"]
        J1[calificar_lead<br/>reintentos + backoff]
        J2[alertas_sla<br/>y escalamiento]
        J3[rescoring_nocturno<br/>vía Batch API]
        J4[retencion_datos<br/>anonimizar/purgar]
        J5[reportes_programados]
    end

    subgraph AI["🤖 Anthropic Claude API"]
        H["claude-haiku-4-5<br/>Scoring · JSON Schema<br/>Prompt caching"]
        S["claude-sonnet-5<br/>Propuestas y resúmenes"]
        B["Batch API<br/>−50 % de costo"]
        CB{{"Circuito de corte<br/>límite de gasto diario"}}
    end

    subgraph SUPA["🗄️ Supabase"]
        AUTH[Auth · JWT + MFA TOTP<br/>OAuth Google Workspace]
        PG[("PostgreSQL 16<br/>RLS en toda tabla<br/>pg_trgm · pgcrypto")]
        ST[Storage<br/>adjuntos de leads]
        RT[Realtime<br/>suscripciones]
    end

    subgraph OBS["📊 Observabilidad"]
        SEN[Sentry<br/>errores + rendimiento]
        BS[Better Stack<br/>logs + uptime]
        AUD[(Log de auditoría<br/>inmutable)]
        SLK[Slack<br/>alertas]
    end

    MAIL[Resend<br/>correo transaccional]

    W --> TS
    W & M & G & C & A --> WAF
    TS --> WAF
    WAF --> RL
    RL --> ING & WH
    ING --> NORM --> DEDUP --> PG
    DEDUP --> SCORE --> J1
    J1 --> CB
    CB -->|dentro del límite| H
    CB -.->|excedido: lead entra<br/>pendiente_calificacion.-> PG
    J1 -.reintento con backoff.-> J1
    H --> PG
    J3 --> B --> PG
    CRUD --> ROUTE --> SLA --> PG
    SLA --> J2 --> MAIL
    J5 --> RPT --> MAIL
    J4 --> PG
    EXP --> AUD
    FE <--> AUTH
    FE <--> CRUD & RPT & EXP
    FE <--> RT
    RT <--> PG
    CRUD --> ST
    RPT --> S
    AUTH -.JWT verificado en<br/>CADA consulta por RLS.-> PG
    PG --> AUD
    VERCEL --> SEN & BS
    ASYNC --> SEN
    SEN & BS --> SLK

    style AI fill:#d97757,color:#fff
    style SUPA fill:#3ecf8e,color:#000
    style EDGE fill:#f38020,color:#fff
    style VERCEL fill:#000,color:#fff
    style OBS fill:#584774,color:#fff
    style DOM fill:#e8e8e8,color:#000
```

## A.2 Capas y responsabilidades

```mermaid
graph LR
    subgraph L1["Capa 1 · Presentación"]
        direction TB
        A1[React Server Components]
        A2[Client Components<br/>solo donde hay interacción]
        A3[shadcn/ui · Tailwind 4]
    end
    subgraph L2["Capa 2 · Aplicación"]
        direction TB
        B1[Route Handlers]
        B2[Validación Zod<br/>en toda frontera]
        B3[Autorización por rol]
    end
    subgraph L3["Capa 3 · Dominio"]
        direction TB
        C1[Entidades y reglas<br/>de negocio]
        C2[Casos de uso]
        C3[Sin dependencias<br/>del framework]
    end
    subgraph L4["Capa 4 · Infraestructura"]
        direction TB
        D1[Drizzle ORM]
        D2[Cliente Anthropic]
        D3[Clientes de servicios<br/>externos]
    end
    subgraph L5["Capa 5 · Datos"]
        direction TB
        E1[PostgreSQL + RLS]
        E2[Storage]
        E3[Redis]
    end

    L1 --> L2 --> L3
    L3 --> L4 --> L5

    style L3 fill:#fff4e6,color:#000
```

**Por qué la capa de dominio no depende del framework.** Las reglas de negocio —cómo se normaliza un teléfono, cuándo dos leads son el mismo, qué ejecutivo recibe qué lead, cuándo vence un SLA— viven en módulos de TypeScript puro sin `import` de Next.js, Supabase ni Anthropic. Tres consecuencias prácticas: las pruebas unitarias corren en milisegundos sin levantar nada; cambiar de ORM o de proveedor de IA no toca la lógica de negocio; y si en el futuro se migra de Next.js a un servidor dedicado, la parte valiosa del sistema se traslada sin reescribirse.

## A.3 Vista de despliegue

```mermaid
graph TB
    subgraph PROD["🏭 Producción"]
        direction LR
        PV[Vercel Production<br/>app.leadspark.pe]
        PS[(Supabase Pro<br/>respaldos diarios + PITR)]
        PA[Clave Anthropic<br/>con tope de gasto]
        PV --- PS
        PV --- PA
    end

    subgraph STG["🧪 Staging"]
        direction LR
        SV[Vercel Preview<br/>staging.leadspark.pe<br/>Basic Auth + noindex]
        SS[(Supabase Free<br/>datos anonimizados)]
        SA[Clave Anthropic<br/>tope USD 5/mes]
        SV --- SS
        SV --- SA
    end

    subgraph PRV["🔍 Preview por PR"]
        direction LR
        RV[URL efímera<br/>por pull request]
        RS[(Supabase Free<br/>datos semilla)]
        RV --- RS
    end

    subgraph DEV["💻 Local"]
        direction LR
        DV[next dev]
        DS[(PostgreSQL<br/>en Docker)]
        DV --- DS
    end

    DEV -->|PR| PRV
    PRV -->|merge a develop| STG
    STG -->|PR develop→main<br/>+ aprobación manual| PROD

    style PROD fill:#0cce6b,color:#000
    style STG fill:#f0b429,color:#000
    style PRV fill:#2088ff,color:#fff
```

| Entorno | Costo | Datos | Quién lo usa |
|---|---:|---|---|
| Producción | USD 135/mes | Reales | Todo el equipo de LeadSpark |
| Staging | USD 0 | Anonimizados de producción, refrescados semanalmente | Gerencia Comercial y Marketing (validación de sprint) |
| Preview por PR | USD 0 | Semilla | Revisores del PR y stakeholders |
| Local | USD 0 | Semilla | Desarrolladores |

Los tres entornos no productivos operan íntegramente sobre planes gratuitos. Esto no es casual: fue uno de los criterios de selección del stack.

## A.4 Flujo de defensa en profundidad

```mermaid
graph LR
    REQ[Petición entrante] --> C1

    subgraph CAPAS["Capas de control"]
        C1[1 · Cloudflare<br/>WAF · DDoS · TLS] --> C2
        C2[2 · Turnstile<br/>+ honeypot] --> C3
        C3[3 · Rate limiting<br/>IP · org · dominio] --> C4
        C4[4 · Validación Zod<br/>esquema estricto] --> C5
        C5[5 · Saneamiento<br/>DOMPurify] --> C6
        C6[6 · Autenticación<br/>JWT + MFA] --> C7
        C7[7 · Autorización<br/>por rol] --> C8
        C8[8 · Row Level Security<br/>en el motor] --> C9
        C9[9 · Auditoría<br/>inmutable]
    end

    C9 --> DAT[(Datos)]

    style C8 fill:#d64545,color:#fff
    style C9 fill:#584774,color:#fff
```

**La capa 8 es la decisiva.** Las capas 1 a 7 pueden fallar por un error de programación: un endpoint que olvida el filtro de organización, un middleware mal configurado, una comprobación de rol invertida. La capa 8 se evalúa dentro de PostgreSQL en cada consulta, leyendo el `organizacion_id` del JWT firmado. Un bug en el backend no puede sortearla — y el bug multi-tenant más frecuente que existe es exactamente ese olvido. Ver [políticas RLS](../seguridad/politicas-rls.sql).
