# Anexo D — Diagrama del Pipeline CI/CD

## D.1 Estrategia de ramas

```mermaid
gitGraph
    commit id: "inicio"
    branch develop
    checkout develop
    commit id: "setup"
    branch feature/LS-101-ingesta
    checkout feature/LS-101-ingesta
    commit id: "endpoint"
    commit id: "dedup"
    checkout develop
    merge feature/LS-101-ingesta tag: "→ staging"
    branch feature/LS-102-scoring
    checkout feature/LS-102-scoring
    commit id: "claude"
    commit id: "anti-injection"
    checkout develop
    merge feature/LS-102-scoring tag: "→ staging"
    checkout main
    merge develop tag: "v2027.03.15 → PRODUCCIÓN"
    checkout develop
    branch hotfix/LS-199-sla
    checkout hotfix/LS-199-sla
    commit id: "fix SLA"
    checkout main
    merge hotfix/LS-199-sla tag: "v2027.03.16 hotfix"
    checkout develop
    merge hotfix/LS-199-sla tag: "backport"
```

| Rama | Entorno | Protección | Quién fusiona |
|---|---|---|---|
| `main` | Producción | 2 aprobaciones · todas las verificaciones en verde · historial lineal · sin force-push · commits firmados | Tech Lead |
| `develop` | Staging | 1 aprobación · verificaciones en verde · sin force-push | Cualquier desarrollador |
| `feature/*` | Preview efímero por PR | Ninguna | Autor |
| `hotfix/*` | Producción (PR express) | 1 aprobación · verificaciones en verde · **backport obligatorio a `develop`** | Tech Lead |

## D.2 Pipeline completo

```mermaid
flowchart TB
    subgraph DEV["👨‍💻 Local — Husky"]
        L1[pre-commit:<br/>lint-staged + Prettier + gitleaks]
        L2[pre-push:<br/>typecheck + tests unitarios]
        L1 --> L2
    end

    PR[Pull Request]

    subgraph CI["🔄 CI · ci.yml — objetivo < 7 min"]
        direction TB
        J1["JOB 1 · Calidad<br/>ESLint · Prettier · tsc --noEmit<br/>+ verificación NEXT_PUBLIC_ y service_role"]
        J2["JOB 2 · Pruebas<br/>Vitest unit + integración<br/>🔒 aislamiento RLS multi-tenant"]
        J3["JOB 3 · Build<br/>next build + caché"]
        J4["JOB 4 · Dependencias<br/>npm audit --audit-level=high<br/>+ licencias"]
        J5["JOB 5 · SAST<br/>CodeQL security-extended"]
        J6["JOB 6 · Secretos<br/>gitleaks"]
        J7["JOB 7 · E2E<br/>Playwright Chromium + WebKit"]
        J8{{"JOB 8 · Puerta de calidad<br/>required status check"}}

        J1 --> J3
        J3 --> J7
        J1 & J2 & J3 & J4 & J5 & J6 & J7 --> J8
    end

    BLK[🚫 Fusión bloqueada]
    MD{Rama destino}

    subgraph CDS["🚀 Staging · cd-staging.yml — automático"]
        direction TB
        S1[Migraciones expand/contract]
        S2[🔒 Verificar RLS activo]
        S3[vercel deploy + alias]
        S4[Smoke tests]
        S5[Verificar cabeceras de seguridad]
        S6[ZAP baseline — informa]
        S7[Lighthouse CI]
        S1 --> S2 --> S3 --> S4 --> S5 --> S6 --> S7
    end

    VAL{{"👥 Validación de negocio<br/>Gerencia Comercial"}}
    PRM[PR develop → main]

    subgraph CDP["🏭 Producción · cd-production.yml"]
        direction TB
        P1[Verificación previa:<br/>CI en verde + migraciones<br/>compatibles hacia atrás]
        P2{{"⏸️ APROBACIÓN MANUAL<br/>GitHub Environment"}}
        P3[Registrar despliegue actual<br/>para posible reversión]
        P4[Respaldo de BD previo]
        P5[Migraciones + verificar RLS]
        P6[vercel deploy --prod<br/>despliegue atómico]
        P7[Smoke tests + cabeceras]
        P8[👁️ Observación 15 min<br/>tasa de error y p95]
        P9{¿Métricas<br/>dentro del umbral?}
        P10[🏷️ Tag + release + changelog]
        P11[⏪ vercel alias → anterior<br/>reversión en < 30 s]

        P1 --> P2 --> P3 --> P4 --> P5 --> P6 --> P7 --> P8 --> P9
        P9 -->|Sí| P10
        P9 -->|No| P11
    end

    subgraph SEC["🛡️ security-scheduled.yml"]
        direction TB
        X1[Diario 03:00<br/>CodeQL sobre main]
        X2[Diario 03:00<br/>auditoría de dependencias<br/>→ issue + Slack si crítica]
        X3[Semanal domingo<br/>ZAP full scan — bloquea]
        X4[Semanal domingo<br/>licencias]
        X5[Semanal domingo<br/>verificar RPO ≤ 24 h<br/>y restaurar RTO ≤ 4 h]
    end

    DEV --> PR --> CI
    J8 -->|❌| BLK
    J8 -->|✅| MD
    MD -->|develop| CDS
    CDS --> VAL --> PRM --> CDP
    MD -->|main| CDP

    style CI fill:#2088ff,color:#fff
    style CDS fill:#f0b429,color:#000
    style CDP fill:#0cce6b,color:#000
    style SEC fill:#d64545,color:#fff
    style BLK fill:#d64545,color:#fff
    style P2 fill:#fff,stroke:#000,stroke-width:3px,color:#000
    style P11 fill:#d64545,color:#fff
```

## D.3 Puertas de calidad y criterios de bloqueo

| # | Verificación | Herramienta | Criterio de fallo | Bloquea |
|---|---|---|---|:-:|
| 1 | Formato de código | Prettier | Cualquier archivo sin formatear | ✅ |
| 2 | Reglas de linting | ESLint 9 | Cualquier error o advertencia | ✅ |
| 3 | Tipos | `tsc --noEmit` estricto | Cualquier error de tipo | ✅ |
| 4 | Secretos en variables públicas | grep personalizado | `NEXT_PUBLIC_*(KEY\|SECRET\|TOKEN\|PASSWORD)` | ✅ |
| 5 | Uso de `service_role` | grep personalizado | Uso fuera de `src/jobs/` | ✅ |
| 6 | Pruebas unitarias | Vitest | Fallo o cobertura < 80 % (< 90 % en dominio) | ✅ |
| 7 | Pruebas de integración | Vitest + PostgreSQL | Cualquier fallo | ✅ |
| 8 | **Aislamiento multi-tenant** | Suite RLS dedicada | La organización A lee datos de la B | ✅ |
| 9 | Compilación | `next build` | Cualquier error | ✅ |
| 10 | Vulnerabilidades en dependencias | `npm audit` | Severidad alta o crítica sin excepción documentada | ✅ |
| 11 | Licencias | `pnpm licenses` | GPL-3.0, AGPL-3.0, SSPL-1.0, BUSL-1.1 | ✅ |
| 12 | Análisis estático de seguridad | CodeQL | Alerta de severidad alta | ✅ |
| 13 | Secretos en el historial | gitleaks | Cualquier coincidencia | ✅ |
| 14 | Flujos críticos | Playwright | Cualquier fallo | ✅ |
| 15 | Migraciones destructivas | grep personalizado | `DROP COLUMN`, `DROP TABLE`, `SET NOT NULL` | ✅ (solo producción) |
| 16 | Cabeceras de seguridad HTTP | curl | Falta HSTS, CSP, X-Frame-Options, etc. | ✅ |
| 17 | DAST baseline | OWASP ZAP | — | ⚠️ Informa |
| 18 | Rendimiento y accesibilidad | Lighthouse CI | Rendimiento < 85 o accesibilidad < 95 | ⚠️ Informa |
| 19 | DAST profundo (semanal) | OWASP ZAP full | Cualquier hallazgo alto | ✅ |

## D.4 Comparativa de estrategias de despliegue evaluadas

```mermaid
quadrantChart
    title Estrategias de despliegue — costo y complejidad frente a velocidad de recuperación
    x-axis "Bajo costo y complejidad" --> "Alto costo y complejidad"
    y-axis "Recuperación lenta" --> "Recuperación rápida"
    quadrant-1 "Óptimo"
    quadrant-2 "Sobredimensionado"
    quadrant-3 "Insuficiente"
    quadrant-4 "Costoso sin beneficio"
    "Despliegue atómico": [0.18, 0.92]
    "Blue-Green": [0.72, 0.88]
    "Canary": [0.80, 0.55]
    "Despliegue directo": [0.08, 0.15]
```

| Estrategia | Costo adicional | Tiempo de reversión | Veredicto |
|---|---:|---|---|
| **Despliegue atómico con reversión instantánea** | USD 0 | **< 30 s** | ✅ **Seleccionada** |
| Blue-Green | ~USD 25/mes (BD duplicada) | ~2 min | ❌ Duplica infraestructura sin beneficio en arquitectura sin servidor |
| Canary | Instrumentación por versión | ~5 min | ❌ Con 3,000 leads/mes, el 5 % del tráfico son 5 leads/día: no detecta nada |
| Despliegue directo | USD 0 | Manual, indefinido | ❌ Incompatible con el objetivo de MTTR < 30 min |

**El factor determinante fue el MTTR (KPI K9, objetivo < 30 min).** Con despliegue atómico, la recuperación no requiere diagnosticar primero: se revierte el alias, el servicio se restablece, y el análisis ocurre después sin presión. Canary habría dado detección más temprana pero no recuperación más rápida. Blue-Green habría dado lo mismo a mayor costo.

## D.5 Ciclo de retroalimentación

```mermaid
flowchart LR
    A[Commit local] -->|~15 s| B[Hooks de Husky]
    B -->|~6 min| C[CI completo]
    C -->|~4 min| D[Staging desplegado]
    D -->|variable| E[Validación de negocio]
    E -->|~5 min + aprobación| F[Producción]
    F -->|15 min| G[Observación]
    G -->|< 30 s si falla| H[⏪ Reversión]

    style B fill:#e8e8e8,color:#000
    style C fill:#2088ff,color:#fff
    style D fill:#f0b429,color:#000
    style F fill:#0cce6b,color:#000
    style H fill:#d64545,color:#fff
```

| Tramo | Duración | Qué se verifica |
|---|---|---|
| Commit → feedback local | ~15 s | Formato, linting del archivo tocado, secretos |
| Push → CI completo | ~6 min | Las 14 verificaciones bloqueantes |
| Merge a `develop` → staging | ~4 min | Migraciones, despliegue, smoke tests, DAST baseline |
| Merge a `main` → producción | ~5 min + aprobación humana | Respaldo, migraciones, despliegue atómico |
| Despliegue → confirmación | 15 min | Tasa de error y latencia p95 |
| Detección → recuperación | **< 30 s** | Reversión automática del alias |

**Lead time total de merge a producción: menos de 1 día** (KPI K8), frente a los ~14 días actuales. La mayor parte de ese día es la espera de la validación de negocio y la ventana de despliegue de los martes y jueves — el tiempo técnico son 11 minutos.
