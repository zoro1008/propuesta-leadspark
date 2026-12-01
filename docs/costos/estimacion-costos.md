# Anexo G — Estimación de Costos Detallada

Todos los montos en dólares estadounidenses (USD). Precios de proveedores vigentes a noviembre de 2026.

---

## G.1 Parámetros base del cálculo

| Parámetro | Valor | Fuente |
|---|---:|---|
| Leads ingresados por mes | 3,000 | Promedio de los últimos 6 meses |
| Tasa de pérdida + duplicación | 18 % | Auditoría de muestra de 400 leads |
| Tasa de conversión lead → cliente | 2.1 % | Ventas cerradas / leads del periodo |
| Ticket promedio del primer contrato | 1,200 | Dato comercial |
| Ejecutivos comerciales | 12 | Nómina |
| Personal de marketing | 6 | Nómina |
| Costo hora cargado — comercial | 9 | Remuneración + cargas / horas productivas |
| Costo hora cargado — marketing | 10 | Ídem |
| Costo hora cargado — TI | 15 | Ídem |
| Días hábiles al mes | 22 | Estándar |
| Semanas al mes | 4.33 | 52 / 12 |

---

## G.2 Cuantificación del problema (línea base)

### G.2.1 Oportunidad perdida

```
Leads perdidos/mes      = 3,000 × 18 %        = 540
Leads perdidos/año      = 540 × 12            = 6,480
Ventas no realizadas    = 6,480 × 2.1 %       = 136.08 → 136
Ingreso no percibido    = 136 × USD 1,200     = USD 163,296/año
```

> **Criterio de prudencia:** se valora a la tasa de conversión *actual* (2.1 %) y no a la objetivo (3.8 %). El beneficio de elevar la conversión se trata por separado y no se suma aquí, para evitar doble conteo.

### G.2.2 Tiempo improductivo

| Concepto | Cálculo | Horas/mes | USD/hora | USD/mes | USD/año |
|---|---|---:|---:|---:|---:|
| Comerciales: transcripción, búsqueda, reconciliación | 12 pers. × 1.5 h/día × 22 días | 396 | 9 | 3,564 | **42,768** |
| Marketing: reportes manuales | 6 pers. × 4 h/sem × 4.33 | 104 | 10 | 1,040 | **12,480** |
| TI: hojas rotas, permisos, recuperaciones | medición directa | 20 | 15 | 300 | **3,600** |
| **Subtotal** | | **520** | | **4,904** | **58,848** |

### G.2.3 Valor esperado del riesgo

| Riesgo | Impacto | Probabilidad anual | Valor esperado |
|---|---:|---:|---:|
| Procedimiento sancionador por Ley N.º 29733 | 30,000 | 12 % | 3,600 |
| Pérdida de datos no recuperable | 15,000 | 10 % | 1,500 |
| Pérdida de cuenta corporativa por falta de controles | 18,000 | 5 % | 900 |
| **Subtotal** | | | **6,000** |

### G.2.4 Impacto total

| Categoría | USD/año | Peso |
|---|---:|---:|
| Oportunidad perdida | 163,296 | 71.6 % |
| Tiempo improductivo | 58,848 | 25.8 % |
| Riesgo esperado | 6,000 | 2.6 % |
| **TOTAL** | **228,144** | **100 %** |

Equivalencias: **USD 19,012/mes** · **USD 625/día calendario** · 1.8 veces el presupuesto mensual de pauta digital.

---

## G.3 Costos recurrentes de infraestructura

| Recurso | Plan | USD/mes | USD/año | Límite del plan | Uso proyectado | Holgura |
|---|---|---:|---:|---|---|---|
| **Vercel** | Pro | 20.00 | 240 | 1 TB ancho de banda, 1,000 h función | ~80 GB, ~120 h | 92 % |
| **Supabase** | Pro | 25.00 | 300 | 8 GB BD, 100 GB storage, 250 GB egreso | 2.1 GB (24 m), ~12 GB, ~40 GB | 74 % |
| **Anthropic Claude API** | Uso | 25.00 | 300 | Sin límite (pago por uso) | USD 18.72 medidos | 34 % margen |
| **Sentry** | Team | 26.00 | 312 | 50 K errores, 100 K transacciones | ~4 K, ~60 K | 40 % |
| **Resend** | Pro | 20.00 | 240 | 50,000 correos/mes | ~12,000 | 76 % |
| **GitHub** | Team (4 usuarios) | 16.00 | 192 | 3,000 min Actions/mes | ~1,400 min | 53 % |
| **Upstash Redis** | Uso | 2.00 | 24 | Pago por comando | ~400 K comandos | — |
| **Cloudflare** | Free | 0.00 | 0 | Ilimitado (WAF, DDoS, DNS, Turnstile) | — | — |
| **Inngest** | Free | 0.00 | 0 | 50,000 ejecuciones/mes | ~10,000 | 80 % |
| **Better Stack** | Free | 0.00 | 0 | 1 GB logs, 10 monitores | ~600 MB, 6 | 40 % |
| **Dominio `.pe`** | Anual | 1.25 | 15 | — | — | — |
| **TOTAL** | | **135.25** | **1,623** | | | |

### Entornos no productivos: USD 0

| Entorno | Servicios | Costo |
|---|---|---:|
| Staging | Supabase Free, Vercel Preview, Resend sandbox, clave IA con tope de USD 5 | 0 |
| Preview por PR | Supabase Free compartido, Vercel Preview | 0 |
| Local | PostgreSQL en Docker | 0 |

Esto es consecuencia directa de la restricción «priorizar herramientas gratuitas o de bajo costo», y fue un criterio explícito de selección del stack: cada servicio se eligió, entre otras razones, por la calidad de su plan gratuito.

---

## G.4 Costo de inteligencia artificial

### G.4.1 Precios de referencia

| Modelo | ID exacto | Entrada / MTok | Salida / MTok | Contexto |
|---|---|---:|---:|---|
| Claude Haiku 4.5 | `claude-haiku-4-5` | 1.00 | 5.00 | 200 K |
| Claude Sonnet 5 | `claude-sonnet-5` | 3.00 | 15.00 | 1 M |

> Sonnet 5 tiene una tarifa introductoria de USD 2.00 / USD 10.00 por MTok vigente hasta el 31-08-2026. **El cálculo usa la tarifa plena, por prudencia.**

### G.4.2 Optimizaciones aplicadas

| Optimización | Efecto | Aplicada en |
|---|---|---|
| **Prompt caching** | Lectura de caché a ~0.1× del precio de entrada; escritura a 1.25× (TTL 5 min) | Rúbrica y prompt de sistema (~1,400 tokens idénticos en toda invocación) |
| **Batch API** | −50 % sobre la tarifa estándar | Re-scoring nocturno y deduplicación semántica masiva (no sensibles a latencia) |
| **Segmentación por modelo** | Haiku 4.5 para alto volumen, Sonnet 5 solo para redacción | Evita ~3× de sobrecosto |
| **Salidas estructuradas** | Elimina reintentos por fallo de parseo | Toda invocación |

### G.4.3 Desglose por caso de uso

#### Calificación de leads — Haiku 4.5, 3,000/mes

| Componente | Tokens | Tarifa efectiva | Costo unitario |
|---|---:|---|---:|
| Entrada cacheada (rúbrica + sistema) | 1,400 | 1.00 × 0.1 / MTok | 0.00014 |
| Entrada nueva (datos del lead) | 400 | 1.00 / MTok | 0.00040 |
| Salida (JSON estructurado) | 350 | 5.00 / MTok | 0.00175 |
| **Total por lead** | | | **0.00229** |
| **Total mensual** | 3,000 leads | | **6.87** |

#### Resumen y redacción de propuestas — Sonnet 5, 300/mes

| Componente | Tokens | Tarifa | Costo unitario |
|---|---:|---|---:|
| Entrada (contexto del lead + historial) | 4,000 | 3.00 / MTok | 0.01200 |
| Salida (propuesta redactada) | 1,200 | 15.00 / MTok | 0.01800 |
| **Total por propuesta** | | | **0.03000** |
| **Total mensual** | 300 propuestas | | **9.00** |

#### Re-scoring nocturno y deduplicación — Haiku 4.5 vía Batch API, 3,000/mes

| Componente | Tokens | Tarifa efectiva (−50 %) | Costo unitario |
|---|---:|---|---:|
| Entrada | 1,800 | 1.00 × 0.5 / MTok | 0.00090 |
| Salida | 200 | 5.00 × 0.5 / MTok | 0.00050 |
| **Total por lote de lead** | | | **0.00140** |
| Aplicado al 68 % de la base (re-scoring parcial) | 2,040 | | **2.85** |

#### Consolidado

| Caso de uso | USD/mes |
|---|---:|
| Calificación de leads | 6.87 |
| Redacción de propuestas | 9.00 |
| Re-scoring y deduplicación (Batch) | 2.85 |
| **Subtotal medido** | **18.72** |
| Margen de variabilidad (+34 %) | 6.28 |
| **Presupuesto asignado** | **25.00** |

### G.4.4 Impacto de las optimizaciones

| Escenario | Costo mensual | Diferencia |
|---|---:|---:|
| Sin ninguna optimización (Sonnet 5 para todo, sin caché, sin batch) | 72.00 | +284 % |
| Solo segmentación por modelo (Haiku para scoring) | 28.65 | +53 % |
| Segmentación + prompt caching | 21.57 | +15 % |
| **Segmentación + caching + Batch API (configuración elegida)** | **18.72** | **—** |

**El prompt caching aislado** ahorra USD 0.00126 por calificación (los 1,400 tokens de rúbrica a 0.1× en lugar de 1×), equivalente a **USD 3.78/mes**. Es modesto hoy; a 30,000 leads/mes serían USD 37.80/mes. La optimización es estructural, no cosmética.

### G.4.5 Escalabilidad del costo de IA

| Leads/mes | Calificación | Propuestas | Batch | Total/mes | Costo por lead |
|---:|---:|---:|---:|---:|---:|
| 3,000 | 6.87 | 9.00 | 2.85 | **18.72** | 0.0062 |
| 10,000 | 22.90 | 20.00 | 10.00 | **52.90** | 0.0053 |
| 30,000 | 68.70 | 50.00 | 29.50 | **148.20** | 0.0049 |

El costo **por lead disminuye** al crecer el volumen: la porción cacheada se amortiza sobre más invocaciones y una proporción mayor del procesamiento migra a Batch API.

---

## G.5 Costos de implementación (no recurrentes)

| Recurso | USD/hora | Horas | Subtotal |
|---|---:|---:|---:|
| Tech Lead / Full Stack Senior — 0.5 FTE × 12 semanas | 30 | 240 | 7,200 |
| Full Stack Semi Senior — 1.0 FTE × 12 semanas | 18 | 480 | 8,640 |
| QA / DevSecOps — 0.3 FTE × 12 semanas | 20 | 144 | 2,880 |
| Diseño UX/UI — 0.25 FTE × 8 semanas | 22 | 80 | 1,760 |
| **Subtotal recursos humanos** | | **944** | **20,480** |
| Pruebas de penetración externas | — | — | 0 (ver nota) |
| Capacitación de usuarios | — | — | 0 (incluida en horas del equipo) |
| Licencias de software de desarrollo | — | — | 0 (stack íntegramente de código abierto) |
| **Contingencia (10 %)** | | | **2,048** |
| **TOTAL IMPLEMENTACIÓN** | | | **22,528** |

### Nota sobre las pruebas de penetración

Una auditoría externa profesional cuesta entre USD 3,000 y USD 6,000. Dada la restricción de presupuesto, se sustituye por:

- OWASP ZAP full scan automatizado semanal (workflow `security-scheduled.yml`)
- Revisión manual estructurada del Tech Lead contra el OWASP Testing Guide
- CodeQL con el conjunto `security-extended` en cada PR y diariamente sobre `main`

**Se recomienda expresamente contratar una auditoría externa dentro de los primeros 12 meses de operación**, una vez que el ROI del proyecto esté materializado y financie el gasto. Con un beneficio recuperado de USD 148,294 en el año 1, los USD 4,500 de una auditoría representan el 3 % de ese retorno.

### Distribución del esfuerzo por sprint

| Sprint | Foco | Horas | % del total |
|---|---|---:|---:|
| 1 | Cimientos técnicos y seguridad estructural | 165 | 17.5 % |
| 2 | Ingesta, deduplicación y endurecimiento | 172 | 18.2 % |
| 3 | Calificación por IA | 148 | 15.7 % |
| 4 | Pipeline comercial, enrutamiento y SLA | 178 | 18.9 % |
| 5 | Analítica y cumplimiento normativo | 156 | 16.5 % |
| 6 | Migración, endurecimiento y puesta en marcha | 125 | 13.2 % |
| **Total** | | **944** | **100 %** |

---

## G.6 Resumen de inversión

| Concepto | Año 1 | Año 2 | Año 3 |
|---|---:|---:|---:|
| Implementación (único) | 22,528 | 0 | 0 |
| Infraestructura y servicios | 1,623 | 1,623 | 1,623 |
| Mantenimiento evolutivo (20 h/mes × USD 25) | 0 (garantía de 3 meses) | 6,000 | 6,000 |
| Auditoría externa recomendada | 0 | 4,500 | 0 |
| **TOTAL** | **24,151** | **12,123** | **7,623** |
| **Acumulado** | **24,151** | **36,274** | **43,897** |

---

## G.7 Análisis de retorno

### G.7.1 ROI

| Concepto | Año 1 | Año 2 | Año 3 |
|---|---:|---:|---:|
| Impacto anual del problema | 228,144 | 228,144 | 228,144 |
| Factor de recuperación | 65 % | 85 % | 90 % |
| **Beneficio recuperado** | **148,294** | **193,922** | **205,330** |
| Inversión del período | 24,151 | 12,123 | 7,623 |
| **Beneficio neto** | **124,143** | **181,799** | **197,707** |
| **ROI del período** | **514 %** | **1,500 %** | **2,594 %** |
| **ROI acumulado** | 514 % | 804 % | 1,147 % |

**Justificación del factor de recuperación.** El año 1 asume 65 %: tres meses sin beneficio alguno (período de implementación) más una curva de adopción progresiva en los nueve restantes. No se asume que el 100 % del impacto desaparece el día del GO-LIVE. El año 2 sube a 85 % con la operación en régimen, y se estabiliza en 90 % — nunca 100 %, porque siempre quedará una fracción irreducible de pérdida.

### G.7.2 Periodo de recuperación

```
Beneficio mensual en régimen (año 1) = 148,294 / 12 = USD 12,358
Payback = 24,151 / 12,358 = 1.95 meses ≈ 2.0 meses
```

| Mes | Beneficio acumulado | Inversión acumulada | Flujo neto |
|---:|---:|---:|---:|
| 0 (GO-LIVE) | 0 | 24,151 | −24,151 |
| 1 | 12,358 | 24,286 | −11,928 |
| **2** | **24,716** | **24,421** | **+295** ← equilibrio |
| 3 | 37,074 | 24,556 | +12,518 |
| 6 | 74,148 | 24,962 | +49,186 |
| 9 | 111,221 | 25,368 | +85,853 |
| 12 | 148,294 | 25,774 | +122,520 |
| 24 | 342,216 | 37,897 | +304,319 |

### G.7.3 Valor actual neto (VAN) y tasa interna de retorno (TIR)

Con una tasa de descuento del 15 % anual (costo de oportunidad del capital para una PYME):

| Período | Flujo de caja | Factor de descuento | Valor presente |
|---|---:|---:|---:|
| Año 0 | −24,151 | 1.0000 | −24,151 |
| Año 1 | +148,294 | 0.8696 | +128,951 |
| Año 2 | +181,799 | 0.7561 | +137,459 |
| Año 3 | +197,707 | 0.6575 | +129,994 |
| **VAN (3 años)** | | | **+372,253** |

**TIR > 500 %.** El flujo del año 1 por sí solo excede en más de seis veces la inversión inicial, lo que sitúa la TIR muy por encima de cualquier umbral de aceptación razonable.

---

## G.8 Comparativa con alternativas

| Concepto | Solución propia | HubSpot Sales Pro | Pipedrive Advanced | Salesforce Sales Cloud |
|---|---:|---:|---:|---:|
| Licencias (18 usuarios) | 0 | 1,620/mes | 630/mes | 2,250/mes |
| Infraestructura | 135/mes | incluida | incluida | incluida |
| Implementación (único) | 22,528 | 3,000–8,000 | 1,500–3,000 | 12,000–25,000 |
| Scoring IA con rúbrica propia | incluido | +2,160/mes (Enterprise) | no disponible | +900/mes (Einstein) |
| Atribución extremo a extremo | incluida | +800/mes (Marketing Hub) | limitada | incluida |
| **Costo año 1** | **24,151** | **27,440** | **9,060** | **49,800** |
| **Costo año 2** | **12,123** | **45,360** | **7,560** | **37,800** |
| **Costo año 3** | **7,623** | **45,360** | **7,560** | **37,800** |
| **Costo 3 años** | **43,897** | **118,160** | **24,180** | **125,400** |
| Propiedad del código | ✅ Total | ❌ | ❌ | ❌ |
| Control de ubicación de los datos | ✅ | ❌ | ❌ | ❌ |
| Rúbrica de scoring propia y versionada | ✅ | Parcial | ❌ | Parcial |
| Reventa como SaaS (multi-tenant) | ✅ | ❌ | ❌ | ❌ |
| Independencia de proveedor | ✅ | ❌ | ❌ | ❌ |

**Sobre Pipedrive.** Es la única alternativa más barata a tres años (USD 24,180 frente a USD 43,897). La diferencia de USD 19,717 compra: scoring con rúbrica propia (Pipedrive no lo ofrece a ningún precio), atribución extremo a extremo completa, control sobre la ubicación de los datos personales —relevante para el cumplimiento de la Ley 29733—, propiedad del código, y la capacidad de revender la plataforma como SaaS. La comparación no es de precio contra precio, sino de alquiler contra activo.

**Punto de equilibrio frente a HubSpot:** mes 11 del año 1. Frente a Salesforce: mes 6.

---

## G.9 Sostenibilidad financiera

| Argumento | Sustento cuantitativo |
|---|---|
| **Relación costo-beneficio** | USD 1,623/año de operación frente a USD 193,922/año de beneficio en régimen: **1 a 119**. Si el beneficio real fuera la cuarta parte de lo estimado, el proyecto seguiría siendo ampliamente rentable. |
| **Punto de equilibrio operativo** | El costo recurrente completo se cubre con **0.11 ventas adicionales al mes**. El proyecto necesita generar una venta extra cada nueve meses para pagar su operación. |
| **Escalamiento sublineal del costo** | Multiplicar por 10 el volumen lleva la infraestructura de USD 135 a ~USD 280/mes (+107 %), mientras el beneficio crece de forma aproximadamente lineal (+900 %). |
| **Sin compromisos de permanencia** | Todos los servicios son mensuales y cancelables. El costo hundido ante una cancelación se limita a la implementación ya realizada. |
| **Sin cautiverio tecnológico** | PostgreSQL estándar (`pg_dump`/`pg_restore`) y Next.js en contenedor Docker. Migrar de proveedor es un fin de semana, lo que limita estructuralmente el riesgo de alza unilateral de precios. |
| **Activo capitalizable** | La plataforma es propiedad de LeadSpark. Al ser multi-tenant desde el diseño, constituye una línea de ingresos potencial como SaaS sin reescritura. |

### Proyección de costo ante crecimiento

| Escenario | Leads/mes | Usuarios | Infraestructura/mes | Variación |
|---|---:|---:|---:|---:|
| Actual | 3,000 | 18 | 135 | — |
| Crecimiento 3× | 9,000 | 30 | 182 | +35 % |
| Crecimiento 10× | 30,000 | 60 | 280 | +107 % |
| Crecimiento 30× (requiere revisión arquitectónica) | 90,000 | 120 | 640 | +374 % |

En el escenario de crecimiento 10×, el beneficio recuperado escalaría proporcionalmente mientras el costo apenas se duplica. El escenario 30× es el punto donde convendría reevaluar la arquitectura (extracción del módulo de ingesta a su propio servicio, vistas materializadas para analítica), pero sigue siendo operable.

---

## G.10 Análisis de sensibilidad

| Escenario | Supuestos | Beneficio año 1 | Inversión año 1 | ROI año 1 | Payback |
|---|---|---:|---:|---:|---:|
| **Optimista** | Recuperación 80 %; implementación según lo previsto | 182,515 | 24,151 | **656 %** | 1.6 meses |
| **Base** | Recuperación 65 %; implementación según lo previsto | 148,294 | 24,151 | **514 %** | 2.0 meses |
| **Pesimista** | Recuperación 40 %; implementación +25 % | 91,258 | 29,783 | **206 %** | 3.9 meses |
| **Muy pesimista** | Recuperación 25 %; implementación +50 % | 57,036 | 35,415 | **61 %** | 7.5 meses |
| **Catastrófico** | Recuperación 15 %; implementación +100 % | 34,222 | 46,679 | **−27 %** | No recupera en año 1 |

**Lectura del análisis.** Incluso en el escenario *muy pesimista* —donde solo se recupera una cuarta parte del impacto identificado y la implementación cuesta un 50 % más de lo presupuestado— el proyecto mantiene un ROI positivo del 61 % y se paga en siete meses y medio.

El escenario *catastrófico* requiere simultáneamente que el impacto real sea seis veces menor al estimado **y** que la implementación duplique su costo. Dado que el componente mayoritario del impacto (USD 163,296 de oportunidad perdida) se deriva de dos parámetros medidos directamente —tasa de pérdida del 18 % auditada sobre muestra, y tasa de conversión del 2.1 % tomada de los registros de ventas—, un error de esa magnitud exigiría que ambas mediciones estuvieran gravemente equivocadas.

**Conclusión:** no existe un escenario razonable en el que la inversión no se recupere dentro del primer año.

---

## G.11 Supuestos declarados

Para que el modelo sea auditable, se listan explícitamente los supuestos que lo sostienen:

1. El volumen de 3,000 leads/mes se mantiene estable durante el horizonte de análisis.
2. El ticket promedio de USD 1,200 no varía significativamente.
3. Las tarifas de los proveedores cloud no sufren alzas superiores al 20 % anual (histórico del sector: 0–10 %).
4. El equipo de implementación se mantiene disponible según la dedicación comprometida.
5. La tasa de conversión objetivo (3.8 %) es alcanzable; se sustenta en la evidencia sectorial sobre el efecto del tiempo de respuesta y la priorización, no en una proyección arbitraria.
6. Las horas improductivas liberadas se reinvierten en actividad comercial productiva — supuesto que depende de la gestión, no de la tecnología, y que está explícitamente contemplado en el riesgo de adopción RA1.
7. No se consideran ingresos por una eventual comercialización SaaS de la plataforma, aunque la arquitectura la habilita.
8. Los precios de la API de Anthropic se calculan a tarifa plena, ignorando la tarifa introductoria vigente de Sonnet 5.
