# Anexo H — Backlog por Sprints

6 sprints de 2 semanas · 12 semanas · 944 horas · Estimación en puntos de historia (escala Fibonacci: 1, 2, 3, 5, 8, 13)

**Definición de Terminado (aplica a toda historia):** código fusionado en `develop`; CI en verde; cobertura del módulo ≥ 80 %; al menos una prueba de integración del camino feliz y una del camino de error; desplegada en staging; validada por el Product Owner; documentación actualizada; cero alertas de CodeQL de severidad alta.

---

## Sprint 1 — Cimientos técnicos y seguridad estructural

**Semanas 1–2 · 165 horas · 42 puntos**

**Objetivo del sprint:** establecer la base sobre la que todo lo demás se construye, y mitigar V1 y V6 **antes** de que exista cualquier dato en el sistema. Retroajustar RLS o rotar secretos filtrados sobre datos de producción es desproporcionadamente más caro que hacerlo al inicio.

| ID | Historia | Pts | Criterios de aceptación |
|---|---|---:|---|
| LS-101 | Como desarrollador, necesito un repositorio con estructura modular y herramientas de calidad configuradas, para que el equipo escriba código consistente desde el primer día | 5 | • Estructura de carpetas por capas (presentación / aplicación / dominio / infraestructura)<br>• TypeScript en modo estricto<br>• ESLint 9 + Prettier + Husky con lint-staged<br>• Hook pre-commit ejecuta formato y gitleaks en < 15 s<br>• Hook pre-push ejecuta typecheck y pruebas unitarias |
| LS-102 | Como equipo, necesitamos tres entornos de Supabase aislados, para probar sin riesgo sobre datos reales | 3 | • Proyectos de desarrollo, staging y producción creados<br>• Credenciales distintas por entorno almacenadas en GitHub Environments<br>• Staging con datos anonimizados<br>• Documentado el procedimiento de refresco semanal de staging |
| LS-103 | Como sistema, necesito el esquema completo con migraciones versionadas, para que el modelo evolucione de forma reproducible | 8 | • Las 13 tablas del modelo creadas con Drizzle<br>• Migraciones en SQL plano, legibles y versionadas<br>• Todos los índices de la sección C.3 del anexo C creados<br>• Extensiones `pg_trgm`, `pgcrypto` y `citext` habilitadas<br>• `pnpm db:migrate` idempotente |
| LS-104 | **Como organización, necesito que mis datos sean invisibles para cualquier otra organización, aunque el backend tenga un bug** | 13 | • RLS activo y forzado en el 100 % de las tablas de negocio<br>• Políticas implementadas según [politicas-rls.sql](../seguridad/politicas-rls.sql)<br>• **`pnpm test:rls-isolation` en verde**: con el token de la org. A, leer un registro de la org. B devuelve conjunto vacío<br>• Un intento de `UPDATE` que mueva un lead a otra organización no afecta filas<br>• `pnpm db:verify-rls` detecta una tabla sin RLS y falla<br>• Trigger de auditoría funcionando sobre `lead`, `usuario`, `consentimiento` y `exportacion`<br>• `UPDATE`/`DELETE` sobre `log_auditoria` fallan con error de permiso |
| LS-105 | Como usuario, necesito autenticarme de forma segura con segundo factor, para que una contraseña robada no comprometa la cuenta | 8 | • Inicio de sesión con correo y contraseña<br>• MFA TOTP obligatorio para `admin` y `gerente`: sin MFA configurado no se puede iniciar sesión<br>• OAuth con Google Workspace restringido al dominio corporativo<br>• Los 5 roles implementados como *custom claims* en el JWT<br>• Contraseña ≥ 12 caracteres, contrastada contra HaveIBeenPwned<br>• Bloqueo tras 5 intentos fallidos con respuesta 429 y `Retry-After`<br>• Mensaje de error idéntico para usuario inexistente y contraseña errónea |
| LS-106 | **Como organización, necesito la certeza de que ningún secreto llega al navegador ni al repositorio** | 5 | • gitleaks en pre-commit y en CI, con hallazgo de prueba bloqueado<br>• Secret Scanning con push protection activado<br>• Verificación automática que falla ante `NEXT_PUBLIC_*(KEY\|SECRET\|TOKEN\|PASSWORD)`<br>• Verificación automática que falla si `service_role` se usa fuera de `src/jobs/`<br>• Validación de variables de entorno con Zod: la app no arranca si falta una |

**Entregables del sprint:** repositorio operativo · esquema con RLS · autenticación con MFA · gestión de secretos verificada.

**Hito H1 — Base técnica certificada.** Aprueba: Tech Lead + Gerencia de TI.

---

## Sprint 2 — Ingesta, deduplicación y endurecimiento del endpoint público

**Semanas 3–4 · 172 horas · 47 puntos**

**Objetivo del sprint:** capturar leads de todos los orígenes sin pérdida ni duplicación, y endurecer la única superficie pública del sistema. Mitiga V2, V3 y V4.

| ID | Historia | Pts | Criterios de aceptación |
|---|---|---:|---|
| LS-201 | Como prospecto, necesito que mi formulario se registre al instante, para recibir respuesta sin depender de que alguien copie mi correo | 8 | • `POST /api/v1/leads` con validación Zod estricta<br>• Normalización: teléfono a E.164, correo en minúsculas y validado, `empresa_canonica` generada<br>• Respuesta 201 en < 400 ms (p95) bajo 50 peticiones concurrentes<br>• Respuesta 202 para leads marcados como sospechosos<br>• Registro de consentimiento con finalidad, versión del texto legal, IP y marca de tiempo |
| LS-202 | **Como ejecutivo, no quiero llamar dos veces al mismo prospecto** | 13 | • Fase 1 determinista: índices únicos sobre `(org, email)` y `(org, telefono)`<br>• Fase 2 semántica: similitud de trigramas sobre `empresa_canonica` + dominio del correo<br>• Umbral ≥ 0.95 → fusión automática conservando ambos orígenes<br>• Umbral 0.82–0.95 → cola de revisión de Operaciones<br>• **Con 1,000 leads de prueba y 15 % de duplicados intencionales: detección ≥ 98 %, cero falsos positivos por encima de 0.95**<br>• Un lead fusionado apunta al original vía `duplicado_de`, no se borra |
| LS-203 | Como marketing, necesito que los leads de Meta y Google entren solos, sin exportar CSV manualmente | 8 | • Receptores `/api/v1/webhooks/meta` y `/api/v1/webhooks/google`<br>• **Firma HMAC-SHA256 verificada antes de procesar; firma inválida → 401**<br>• Marca de tiempo desfasada más de 5 minutos → rechazo<br>• Metadatos de campaña (UTM, campaña, conjunto, anuncio) persistidos en `metadatos_campana`<br>• Alerta si el volumen de un canal cae a cero durante 6 horas |
| LS-204 | Como operaciones, necesito cargar leads de ferias desde un CSV | 5 | • Carga con previsualización de las primeras 20 filas antes de confirmar<br>• Reporte de errores por fila, sin abortar el lote completo<br>• Deduplicación aplicada igual que en la ingesta individual<br>• Límite de 5,000 filas por archivo |
| LS-205 | **Como organización, necesito que un bot no pueda inundar el pipeline ni agotar el presupuesto de IA** | 8 | • Cloudflare Turnstile en el widget, validado del lado del servidor<br>• Honeypot: un envío con el campo oculto completado se descarta silenciosamente<br>• Rate limiting: 5/min por IP, 100/h por organización, 20/h por dominio de correo<br>• Respuesta 429 con cabecera `Retry-After`<br>• Validación semántica previa (MX del dominio, prefijo telefónico): un lead que no la supera **no consume IA**<br>• Alerta a Slack ante desviación > 3σ en el volumen horario |
| LS-206 | **Como ejecutivo, necesito que abrir un lead en el panel no ejecute código de un atacante** | 5 | • Saneamiento DOMPurify del lado del servidor en todo campo de texto libre<br>• CSP con *nonce* por petición, sin `unsafe-inline` ni `unsafe-eval`<br>• `dangerouslySetInnerHTML` prohibido por regla de ESLint que falla el build<br>• Cookies `HttpOnly`, `Secure`, `SameSite=Lax`<br>• **Las 10 cargas útiles XSS del conjunto de prueba se renderizan como texto plano** |
| LS-207 | Como organización, necesito que la búsqueda del pipeline no pueda usarse para leer la base entera | 5 | • Consultas parametrizadas exclusivamente; `sql.raw()` prohibido sin revisión<br>• `ORDER BY` y campos de filtro validados con `z.enum` (lista blanca)<br>• Término de búsqueda de `pg_trgm` parametrizado, no interpolado<br>• Regla de ESLint contra *template literals* dentro de `sql`<br>• **Las 8 cargas útiles de inyección del conjunto de prueba no alteran la consulta**<br>• El rol de aplicación carece de `DROP`, `TRUNCATE` y `ALTER` |

**Hito H2 — Ingesta en producción paralela.** Leads reales ingresando a la plataforma simultáneamente a la hoja de cálculo. Aprueba: Operaciones.

---

## Sprint 3 — Calificación inteligente

**Semanas 5–6 · 148 horas · 39 puntos**

**Objetivo del sprint:** puntuar y resumir automáticamente cada lead, con degradación controlada y defensa frente a inyección de prompt. Mitiga V5.

| ID | Historia | Pts | Criterios de aceptación |
|---|---|---:|---|
| LS-301 | Como ejecutivo, necesito saber qué lead vale más antes de empezar a llamar | 13 | • Integración con `claude-haiku-4-5`<br>• **Salida estructurada con JSON Schema**: score 0–100, categoría, resumen, señales, acción recomendada, confianza<br>• **Con 500 leads de prueba: 0 % de errores de parseo**<br>• Latencia p95 de la calificación < 10 s<br>• Persistencia en `calificacion_ia` con tokens consumidos y costo<br>• **Costo medido por lead calificado ≤ USD 0.0025** |
| LS-302 | Como Product Owner, necesito ajustar los criterios de calificación sin esperar un despliegue | 8 | • Editor de rúbrica en la interfaz, accesible a `admin` y `gerente`<br>• Rúbricas versionadas e inmutables: editar crea una versión nueva<br>• Una sola versión activa por organización en cada momento<br>• Posibilidad de A/B entre dos versiones sobre el mismo conjunto de leads<br>• Campo `precision_medida` alimentado por el resultado real (KPI K4) |
| LS-303 | Como organización, necesito que la IA sea económica a escala | 5 | • Prompt caching activo sobre el bloque de sistema (~1,400 tokens)<br>• `cache_read_input_tokens` > 0 verificado en las respuestas<br>• Re-scoring nocturno vía Batch API con 50 % de descuento<br>• Tablero interno de consumo de tokens y costo acumulado del mes |
| LS-304 | **Como organización, necesito que un prospecto no pueda manipular su propio score ni robar nuestra rúbrica** | 8 | • Rúbrica en el `system` prompt; datos del lead en el turno de usuario encapsulados en `<lead_data>…</lead_data>`<br>• Instrucción explícita de tratar el contenido delimitado como dato, nunca como orden<br>• Validación de rango en la salida: score entero 0–100, categoría dentro del enum, resumen ≤ 500 caracteres<br>• Detección de patrones de inyección (`ignore previous`, `system prompt`, `instructions`) → marca para revisión<br>• Ningún lead supera score 95 sin validación humana<br>• La `accion_recomendada` nunca se ejecuta automáticamente si es irreversible<br>• **Ninguna de las 15 cargas útiles de inyección del conjunto de prueba altera el score ni exfiltra el prompt** |
| LS-305 | **Como organización, necesito que una caída del proveedor de IA no me haga perder leads** | 5 | • Calificación en cola de Inngest con reintentos y *backoff* exponencial (máx. 4)<br>• **Con la API de IA deshabilitada, la ingesta sigue respondiendo 201** y los leads entran como `pendiente_calificacion`<br>• Al restaurarse el servicio, la cola se procesa sin pérdida<br>• Circuito de corte por límite de gasto diario: superado el umbral, la calificación se suspende y la ingesta continúa<br>• Alerta a Slack al activarse el circuito |

**Hito H3 — IA validada por el negocio.** Precisión del scoring ≥ 70 % sobre una muestra de 200 leads revisados manualmente. Aprueba: Gerencia Comercial.

---

## Sprint 4 — Pipeline comercial, enrutamiento y SLA

**Semanas 7–8 · 178 horas · 50 puntos**

**Objetivo del sprint:** entregar la herramienta de trabajo diaria del equipo comercial. Mitiga V7 **junto con** la funcionalidad de exportación, nunca después.

| ID | Historia | Pts | Criterios de aceptación |
|---|---|---:|---|
| LS-401 | Como ejecutivo, necesito ver y mover mis leads en un tablero visual | 13 | • Kanban con las 7 etapas del pipeline<br>• Arrastre entre columnas con persistencia y registro en la bitácora<br>• Filtros por score, origen, antigüedad, categoría y etiquetas<br>• Búsqueda por nombre, empresa, correo y teléfono<br>• **Con 5,000 leads: carga en < 2 s (p95)**<br>• Paginación por cursor, no por desplazamiento |
| LS-402 | Como ejecutivo, necesito ver todo el historial de un lead en un solo lugar | 8 | • Ficha con datos, score, resumen de IA y señales<br>• Historial cronológico de interacciones con autor y marca de tiempo<br>• Registro de nueva interacción (llamada, correo, WhatsApp, reunión, nota)<br>• Adjuntos con nombre de archivo saneado<br>• Las interacciones no son editables ni eliminables |
| LS-403 | Como gerente, necesito que los leads se repartan solos y de forma equilibrada | 8 | • Motor de reglas configurable desde la interfaz, sin desplegar código<br>• Condiciones por territorio, sector, score y canal<br>• Estrategias: round-robin, menor carga, usuario fijo<br>• Respeta `capacidad_leads` y `disponible` de cada ejecutivo<br>• Las reglas se evalúan por prioridad; la primera coincidencia gana<br>• Si ninguna regla coincide, el lead queda sin asignar y se alerta |
| LS-404 | **Como gerente, necesito enterarme de que un lead caliente no fue contactado antes que el cliente** | 8 | • Cronómetro de SLA por categoría: caliente 5 min, tibio 2 h, frío 24 h<br>• Semáforo en vivo en el panel vía Supabase Realtime<br>• **Un lead nuevo aparece en el panel del ejecutivo asignado en < 15 s**<br>• **Caliente sin contacto a los 5 min → alerta al supervisor; a los 15 min → reasignación automática**<br>• Todo cambio de estado del cronómetro genera un `EVENTO_SLA`<br>• KPI K7 calculable desde esos eventos |
| LS-405 | Como ejecutivo, necesito enterarme de un lead nuevo aunque no tenga el panel abierto | 5 | • Correo transaccional vía Resend al asignarse un lead<br>• Notificación push del navegador (Web Push API)<br>• Correo de escalamiento al supervisor ante vencimiento de SLA<br>• Enlace de baja en todo correo saliente |
| LS-406 | **Como organización, necesito que nadie pueda descargarse la base completa en un clic** | 8 | • Exportación CSV restringida a `admin` y `gerente`; el rol `comercial` exporta solo su cartera<br>• **Verificado a nivel de API, no solo de interfaz**<br>• Cuota: 500 registros por operación, 2,000 por usuario y día<br>• Toda exportación registrada en `exportacion` con usuario, filtros, cantidad, IP y marca de tiempo<br>• **Exportación > 200 registros → notificación automática al gerente**<br>• Marca de agua: columna con identificador único rastreable en cada archivo generado<br>• El registro de exportaciones es inmutable |

**Hito H4 — Pipeline aceptado por usuarios.** Tres ejecutivos usan la plataforma durante una semana completa y la aprueban. Aprueba: Gerencia Comercial.

---

## Sprint 5 — Analítica, atribución y cumplimiento normativo

**Semanas 9–10 · 156 horas · 44 puntos**

**Objetivo del sprint:** dar visibilidad a Dirección y Marketing, y cerrar el cumplimiento de la Ley N.º 29733. Mitiga V8.

| ID | Historia | Pts | Criterios de aceptación |
|---|---|---:|---|
| LS-501 | Como dirección, necesito ver el estado del negocio sin pedírselo a nadie | 13 | • Los 10 KPIs del documento en vivo<br>• Embudo de conversión por etapa<br>• Ranking del equipo comercial<br>• Mapa de calor de cumplimiento de SLA<br>• **Las cifras coinciden exactamente con una consulta SQL de control**<br>• **Actualización con retardo máximo de 60 s**<br>• Cada métrica muestra su fórmula al pasar el cursor |
| LS-502 | Como marketing, necesito saber qué campaña genera ingresos, no solo leads | 13 | • Atribución extremo a extremo: UTM → lead → oportunidad → ingreso<br>• CPL efectivo por canal y campaña (requiere `inversion_mes` en `origen_campana`)<br>• ROAS por campaña<br>• Comparativa de calidad de lead por origen (score medio, tasa de conversión)<br>• Exportación a CSV respetando los controles de LS-406 |
| LS-503 | Como gerente, necesito el reporte semanal en mi correo sin pedirlo | 5 | • Reporte programado semanal (lunes 08:00) y mensual (día 1)<br>• Contenido configurable por destinatario<br>• Enlace directo al tablero<br>• Generación vía trabajo de Inngest con reintentos |
| LS-504 | **Como responsable legal, necesito acreditar que tratamos datos personales conforme a la ley** | 8 | • Registro de consentimiento con finalidad, versión del texto legal, canal, IP y marca de tiempo<br>• El consentimiento no es editable; solo revocable<br>• Bitácora de auditoría consultable por `admin` y `gerente`, con filtros por usuario, acción y rango de fechas<br>• **`UPDATE`/`DELETE` sobre la bitácora fallan con error de permiso (verificado con intento explícito)**<br>• Inventario de encargados de tratamiento documentado |
| LS-505 | **Como titular de datos, necesito poder acceder a mis datos y pedir que los eliminen** | 5 | • Portal público en `/privacidad/mis-datos`<br>• Verificación de identidad por correo<br>• Descarga de los datos propios en formato legible<br>• Solicitud de rectificación y de eliminación<br>• SLA interno de 8 días hábiles con alerta al responsable<br>• **Flujo completo probado extremo a extremo** |
| LS-506 | **Como organización, necesito que los datos se purguen solos cuando ya no hay base para conservarlos** | 5 | • `purgar_despues_de` calculada al crear el lead (24 meses sin interacción, para no convertidos)<br>• Trabajo programado de Inngest que anonimiza: anula nombre, correo, teléfono, mensaje e IP<br>• Preserva score, categoría, estado y fechas para la analítica agregada<br>• **Probado sobre datos de prueba con fecha forzada**<br>• Una revocación de consentimiento dispara la anonimización inmediata<br>• Purga de `log_auditoria` con más de 12 meses |

**Hito H5 — Cumplimiento certificado.** Checklist del dominio 14 completo y validado. Aprueba: Legal / Protección de Datos.

---

## Sprint 6 — Migración, endurecimiento y puesta en marcha

**Semanas 11–12 · 125 horas · 34 puntos**

**Objetivo del sprint:** trasladar el histórico, validar la seguridad, capacitar al equipo y salir a producción sin interrumpir la operación comercial.

| ID | Historia | Pts | Criterios de aceptación |
|---|---|---:|---|
| LS-601 | Como organización, necesito que los 40,000 contactos históricos estén en la plataforma, sin duplicados y sin pérdidas | 13 | • Script de migración con normalización y deduplicación<br>• **Tres pasadas: ensayo en staging → validación → producción**<br>• Respaldo completo previo<br>• **100 % de los registros migrados, 0 pérdidas**<br>• Reporte de reconciliación registro a registro<br>• Reducción esperada a ~35,600 únicos, revisada y aprobada por Operaciones<br>• La hoja original se conserva en modo solo lectura durante 90 días |
| LS-602 | Como organización, necesito confirmar que el sistema resiste un ataque | 8 | • OWASP ZAP full scan contra staging<br>• Revisión manual del Tech Lead contra el OWASP Testing Guide<br>• Verificación de las 8 vulnerabilidades identificadas con su conjunto de pruebas<br>• **Cero hallazgos críticos o altos abiertos tras la corrección**<br>• Informe firmado |
| LS-603 | Como organización, necesito saber que el sistema aguanta si crecemos | 5 | • Prueba de carga simulando 30,000 leads/mes (10× el volumen actual)<br>• **Sin degradación de la latencia p95**<br>• Panel con 20,000 leads carga en < 2 s<br>• Identificación de cuellos de botella y plan de mitigación documentado |
| LS-604 | Como organización, necesito la certeza de que podemos recuperarnos de un desastre | 3 | • **Prueba de restauración ejecutada y documentada**<br>• **RPO ≤ 24 h verificado**<br>• **RTO ≤ 4 h verificado y cronometrado**<br>• Job `verificar-respaldo` en verde<br>• Runbook de restauración paso a paso |
| LS-605 | Como usuario, necesito saber usar la plataforma antes de que apaguen la hoja de cálculo | 5 | • 2 sesiones de 2 h para el equipo comercial (grupos de 6)<br>• 1 sesión de 2 h para marketing y gerencia<br>• Manual de usuario con capturas<br>• Runbook de operación para TI<br>• **≥ 90 % de los usuarios completa la capacitación y aprueba la evaluación práctica** |
| LS-606 | Como organización, necesito migrar sin interrumpir las ventas | — | • **Marcha blanca de 5 días en operación paralela**<br>• **Los datos de la plataforma y de la hoja coinciden al 100 %**<br>• Soporte dedicado durante la primera semana<br>• Los 13 dominios del checklist de pre-lanzamiento marcados con evidencia<br>• **Fecha dura de apagado de la hoja: 10 días hábiles post GO-LIVE** |

**Hito H6 — GO-LIVE.** Checklist de pre-lanzamiento al 100 % + cero hallazgos críticos. Aprueba: **Dirección General**.

---

## Resumen de capacidad y distribución

| Sprint | Puntos | Horas | Foco principal | Vulnerabilidades mitigadas |
|---|---:|---:|---|---|
| 1 | 42 | 165 | Cimientos y seguridad estructural | **V1, V6** |
| 2 | 47 | 172 | Ingesta y endurecimiento público | **V2, V3, V4** |
| 3 | 39 | 148 | Calificación por IA | **V5** |
| 4 | 50 | 178 | Pipeline comercial y SLA | **V7** |
| 5 | 44 | 156 | Analítica y cumplimiento | **V8** |
| 6 | 34 | 125 | Migración y puesta en marcha | Verificación de las 8 |
| **Total** | **256** | **944** | | **8 de 8** |

**Velocidad promedio:** 42.7 puntos por sprint. El Sprint 4 es el de mayor carga (50 puntos) porque concentra la entrega de la herramienta de trabajo diaria; el Sprint 6 es el más ligero (34) para dejar margen ante hallazgos del pentest — el riesgo RS1 del registro de riesgos.

## Backlog de fase 2 (fuera del alcance de las 12 semanas)

Declarado explícitamente para delimitar el alcance y prevenir el riesgo RO2 (alcance creciente).

| ID | Historia | Motivo de la postergación |
|---|---|---|
| LS-701 | Integración con WhatsApp Business API | Verificación de Meta: 4–6 semanas de trámite ajeno al control del proyecto |
| LS-702 | Secuencias de nutrición multicanal | Depende de F4 estabilizado y de datos de comportamiento acumulados |
| LS-703 | Aplicación móvil nativa | La PWA responsiva cubre el caso de uso en campo a una fracción del costo |
| LS-704 | Modelo de scoring propio entrenado | Requiere ≥ 6 meses de datos etiquetados que hoy no existen |
| LS-705 | Integración con el sistema contable | Baja prioridad relativa; se resuelve con exportación programada |
| LS-706 | Portal de autoservicio para clientes | Requiere definición comercial previa |
| LS-707 | Modo multi-tenant comercializable como SaaS | La arquitectura ya lo soporta; falta la decisión de negocio y la capa de facturación |
