# Anexo B — Ciclo de vida del Lead

## B.1 Secuencia completa: de la captura al contacto en menos de 5 minutos

```mermaid
sequenceDiagram
    autonumber
    participant P as Prospecto
    participant CF as Cloudflare<br/>WAF + Turnstile + Rate Limit
    participant API as API de ingesta
    participant DB as PostgreSQL
    participant Q as Inngest (cola)
    participant IA as Claude Haiku 4.5
    participant E as Ejecutivo comercial
    participant S as Supervisor

    P->>CF: Envía formulario
    CF->>CF: WAF · Turnstile · cuota por IP
    alt Bot o cuota excedida
        CF-->>P: 429 / desafío
    else Tráfico legítimo
        CF->>API: POST /api/v1/leads
        API->>API: Validación Zod · normalización<br/>E.164 · email · empresa canónica
        API->>API: Saneamiento DOMPurify (anti-XSS)
        API->>API: Validación semántica previa<br/>MX del dominio · prefijo telefónico
        alt No supera la validación semántica
            API->>DB: INSERT como sospechoso (NO consume IA)
            API-->>P: 202 Accepted
        else Lead válido
            API->>DB: Buscar duplicado<br/>(índice único + similitud trigrama)
            alt Similitud ≥ 0.95 — duplicado cierto
                DB-->>API: Lead existente
                API->>DB: Fusionar orígenes · registrar interacción
                API-->>P: 200 OK (ya registrado)
            else Similitud 0.82–0.95 — posible duplicado
                API->>DB: INSERT marcado para revisión
                API-->>P: 201 Created
            else Lead nuevo
                API->>DB: INSERT (estado: pendiente_calificacion)
                API-->>P: 201 Created · ACUSE EN < 400 ms
                Note over API,P: El acuse NO espera a la IA.<br/>Desacople deliberado.
                API->>Q: Encolar calificar_lead
                Q->>Q: Verificar circuito de corte<br/>(límite de gasto diario)
                alt Límite de gasto excedido
                    Q->>DB: Dejar pendiente_calificacion
                    Q->>S: Alerta a Slack
                else Dentro del límite
                    Q->>IA: Rúbrica cacheada + <lead_data> delimitado
                    alt La API de IA falla
                        IA-->>Q: Error
                        Q-->>Q: Reintento con backoff exponencial
                        Note over Q: Máx. 4 reintentos.<br/>Agotados: queda pendiente.
                    else Respuesta correcta
                        IA-->>Q: JSON validado por esquema
                        Q->>Q: Validar rango: score 0–100,<br/>categoría en enum, resumen ≤ 500 car.
                        Q->>DB: UPDATE score · categoría · resumen
                    end
                end
                Q->>DB: Aplicar reglas de enrutamiento
                Q->>DB: Asignar ejecutivo · iniciar cronómetro SLA
                DB-->>E: Realtime: lead nuevo en el panel
                Q-->>E: Correo + notificación push
                Note over E: SLA según categoría:<br/>caliente 5 min · tibio 2 h · frío 24 h
                alt Contacto dentro del SLA
                    E->>DB: Registrar interacción
                    DB->>DB: EVENTO_SLA: cumplido
                else SLA vencido
                    Q->>S: Escalar a supervisor
                    DB->>DB: EVENTO_SLA: vencido
                    Note over Q: Caliente: a los 15 min<br/>se reasigna automáticamente
                end
            end
        end
    end
```

### Tiempos objetivo del flujo

| Punto de medición | Objetivo (p95) | Por qué importa |
|---|---|---|
| Acuse HTTP al prospecto | < 400 ms | Un formulario que tarda bloquea la conversión en el propio formulario |
| Calificación completada | < 10 s | Debe estar lista antes de que el ejecutivo abra su panel |
| Lead visible y asignado | < 15 s | Es el punto donde arranca el SLA real |
| Primer contacto — categoría caliente | < 5 min | KPI K1, el indicador principal del proyecto |

## B.2 Máquina de estados del lead

```mermaid
stateDiagram-v2
    [*] --> Ingresado: POST /api/v1/leads

    Ingresado --> Sospechoso: falla validación semántica
    Ingresado --> Duplicado: similitud ≥ 0.95
    Ingresado --> PendienteCalificacion: lead válido y único

    Sospechoso --> PendienteCalificacion: revisión manual lo aprueba
    Sospechoso --> Descartado: revisión manual lo rechaza

    Duplicado --> [*]: fusionado con el lead original

    PendienteCalificacion --> Calificado: IA responde
    PendienteCalificacion --> PendienteCalificacion: reintento con backoff
    PendienteCalificacion --> Calificado: calificación manual (degradación)

    Calificado --> Asignado: motor de reglas asigna ejecutivo

    Asignado --> Contactado: primer contacto registrado
    Asignado --> Escalado: SLA vencido
    Escalado --> Asignado: reasignado automáticamente
    Escalado --> Contactado: el supervisor contacta

    Contactado --> EnCalificacion: conversación en curso
    EnCalificacion --> Propuesta: propuesta enviada
    EnCalificacion --> Perdido: no califica o no responde

    Propuesta --> Negociacion: el prospecto responde
    Propuesta --> Perdido: sin respuesta tras seguimiento

    Negociacion --> Ganado: contrato cerrado
    Negociacion --> Perdido: decisión negativa

    Ganado --> [*]
    Perdido --> Nutricion: categoría tibio o frío
    Nutricion --> Contactado: reactivación
    Nutricion --> Anonimizado: 24 meses sin interacción
    Descartado --> Anonimizado: política de retención
    Anonimizado --> [*]

    note right of Anonimizado
        Tarea programada de retención.
        Ley N.º 29733: el plazo de
        conservación debe limitarse a
        lo necesario para la finalidad.
    end note

    note right of PendienteCalificacion
        Estado clave de la degradación
        controlada: si la IA no responde,
        el lead ESTÁ en el sistema y es
        trabajable manualmente.
        Nunca se pierde.
    end note
```

## B.3 Lógica de deduplicación en dos fases

```mermaid
flowchart TB
    IN[Lead entrante normalizado] --> F1

    subgraph FASE1["Fase 1 · Determinista (índices únicos)"]
        F1{¿Coincide<br/>organizacion_id +<br/>email_normalizado?}
        F2{¿Coincide<br/>organizacion_id +<br/>telefono_e164?}
        F1 -->|No| F2
    end

    F1 -->|Sí| DUP[Duplicado cierto]
    F2 -->|Sí| DUP

    F2 -->|No| FASE2

    subgraph FASE2["Fase 2 · Semántica (pg_trgm)"]
        S1[Calcular similitud de trigramas<br/>sobre empresa_canonica<br/>+ dominio del correo]
        S2{Valor de<br/>similitud}
        S1 --> S2
    end

    S2 -->|≥ 0.95| DUP
    S2 -->|0.82 – 0.95| REV[Marcar para<br/>revisión humana]
    S2 -->|< 0.82| NUEVO[Lead nuevo]

    DUP --> MERGE[Fusionar:<br/>conservar ambos orígenes,<br/>sumar interacción,<br/>mantener la asignación existente]
    REV --> COLA[Cola de revisión<br/>de Operaciones]
    COLA -->|confirmado duplicado| MERGE
    COLA -->|confirmado distinto| NUEVO
    NUEVO --> INS[INSERT + encolar calificación]
    MERGE --> FIN[Responder 200 OK]
    INS --> FIN2[Responder 201 Created]

    style DUP fill:#f0b429,color:#000
    style NUEVO fill:#0cce6b,color:#000
    style REV fill:#2088ff,color:#fff
```

**Por qué dos umbrales y no uno.** Un único umbral obliga a elegir entre perder leads legítimos (umbral bajo: fusiona cosas distintas) o seguir con duplicados (umbral alto: no fusiona nada). La banda intermedia 0.82–0.95 traslada la decisión ambigua a una persona, pero solo en los casos realmente ambiguos — que en las pruebas con 1,000 leads fueron menos del 4 %. El criterio de aceptación del Sprint 2 es detectar ≥ 98 % de los duplicados con **cero** falsos positivos por encima de 0.95.

## B.4 Matriz de SLA y escalamiento

```mermaid
gantt
    title Cronómetro de SLA por categoría de lead
    dateFormat mm
    axisFormat %M min

    section Caliente
    Ventana de respuesta      :done, c1, 00, 5m
    Alerta al supervisor      :crit, c2, 05, 1m
    Reasignación automática   :crit, c3, 15, 1m

    section Tibio
    Ventana de respuesta      :done, t1, 00, 120m
    Alerta al supervisor      :crit, t2, 120, 5m

    section Frío
    Ventana de respuesta      :done, f1, 00, 240m
```

| Categoría | Score | SLA | A su vencimiento | A los 3× del SLA |
|---|---|---|---|---|
| **Caliente** | 75–100 | 5 minutos | Alerta al supervisor | Reasignación automática al ejecutivo disponible con menor carga |
| **Tibio** | 40–74 | 2 horas | Alerta al supervisor | Entra en secuencia de nutrición |
| **Frío** | 1–39 | 24 horas | Secuencia de nutrición automatizada | — |
| **Descartado** | 0 | — | No se asigna | Anonimización a los 24 meses |

Todo cambio de estado del cronómetro genera un registro en `EVENTO_SLA`, que es la fuente del KPI K7 (cumplimiento de SLA) y la evidencia para investigar cualquier reclamo en menos de dos minutos.
