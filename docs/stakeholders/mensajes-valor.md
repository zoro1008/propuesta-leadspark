# Anexo I — Mensajes de Valor por Stakeholder

Versión ampliada de la sección 9 del documento principal. Cada ficha incluye el mensaje completo, el guion de presentación de 3 minutos y las objeciones previstas con su respuesta.

**Marco aplicado:** Qué se implementa → Por qué se implementa → Impacto esperado.

**Regla de redacción:** el lenguaje se adapta al destinatario. Solo la ficha de TI usa terminología de ingeniería; en todas las demás, un término técnico es un error de comunicación.

---

## I.1 Dirección General (CEO)

### Mensaje

**Qué se implementa.** Una plataforma propia donde cada contacto que llega a LeadSpark queda registrado al instante, se clasifica solo según cuánto puede valer, y llega al vendedor correcto en menos de cinco minutos. Reemplaza la hoja de cálculo compartida que hoy sostiene toda la operación comercial.

**Por qué se implementa.** Hoy LeadSpark paga USD 41 por cada contacto que entra y descarta 18 de cada 100 antes de intentar venderles. No por falta de esfuerzo del equipo, sino porque el proceso depende de que alguien copie un correo a una hoja a tiempo. Ese 18 % equivale a USD 163,296 al año en ventas que nunca ocurren, a lo que se suman USD 58,848 en horas del equipo dedicadas a tareas que una máquina hace gratis, y USD 6,000 de riesgo legal esperado. El total es de USD 228,144 anuales — más de lo que cuesta la mitad del equipo comercial.

**Impacto esperado.**

| Indicador | Valor |
|---|---:|
| Inversión total año 1 | USD 24,151 |
| Valor recuperado año 1 | USD 148,294 |
| **ROI año 1** | **514 %** |
| **Recuperación de la inversión** | **2.0 meses** |
| ROI año 2 | 2,444 % |
| Costo de operar la plataforma | USD 4.45 por día |
| Contratos adicionales al año | +51 (≈ USD 61,200) |
| ROI en el escenario muy pesimista | 61 % (payback 7.5 meses) |

### Guion de presentación (3 minutos)

1. **Abrir con la cifra, no con la solución.** «Estimamos que el proceso actual de gestión de leads le cuesta a LeadSpark USD 228,000 al año. Déjeme mostrarle de dónde sale ese número.» *(45 s — desglose de las tres categorías)*
2. **La causa, en una frase.** «No es un problema de esfuerzo del equipo comercial. Es que el proceso tiene un paso manual —copiar un correo a una hoja— donde las cosas se pierden.» *(20 s)*
3. **La solución, sin tecnicismos.** «Una plataforma propia que elimina ese paso y además ordena los contactos por cuánto pueden valer.» *(30 s)*
4. **El número que importa.** «Cuesta USD 24,151 el primer año y se paga en dos meses con lo que hoy se pierde. A partir del tercer mes, todo lo recuperado es margen.» *(30 s)*
5. **El riesgo de no hacerlo.** «Hay 40,000 contactos con datos personales en una hoja compartida cuyo enlace se envió a ex-colaboradores. La exposición regulatoria es de hasta 100 UIT.» *(25 s)*
6. **Cerrar con la pregunta correcta.** «La decisión no es si podemos permitirnos invertir 24,000 dólares. Es si podemos permitirnos seguir perdiendo 19,000 cada mes.» *(10 s)*

### Objeciones previstas

| Objeción | Respuesta |
|---|---|
| *«¿No es más barato un CRM comercial?»* | A tres años, la solución propia cuesta USD 43,897 frente a USD 118,160 de HubSpot o USD 125,400 de Salesforce. Solo Pipedrive es más barato (USD 24,180), pero no ofrece scoring con rúbrica propia a ningún precio, ni control sobre dónde residen los datos personales. La diferencia de USD 19,717 compra un activo en lugar de un alquiler. |
| *«¿Y si las cifras están infladas?»* | El análisis de sensibilidad contempla cuatro escenarios. Incluso recuperando solo una cuarta parte del impacto y con la implementación costando un 50 % más, el ROI sigue siendo del 61 % y se paga en siete meses y medio. |
| *«¿Y si el equipo no la usa?»* | Es el riesgo de mayor exposición del proyecto (RA1, exposición 16) y está explícitamente gestionado: tres ejecutivos participan como usuarios tempranos desde el Sprint 4, la comunicación se enfoca en el beneficio individual y no en el control, y hay fecha dura de apagado de la hoja. |
| *«¿Podemos hacerlo más rápido?»* | Reducir el plazo significaría recortar la fase de seguridad o la de migración. Ninguna de las dos es prescindible cuando se trasladan datos personales de 40,000 titulares. |

---

## I.2 Marketing

### Mensaje

**Qué se implementa.** Seguimiento completo del recorrido de cada contacto, desde el anuncio que lo trajo hasta el contrato firmado, con un tablero que se actualiza solo y reportes que llegan por correo cada lunes.

**Por qué se implementa.** Hoy Marketing invierte el presupuesto de pauta sin saber qué campaña genera ingresos: se mide volumen de leads, no calidad. Una campaña que trae 400 contactos sin intención de compra parece mejor que una que trae 80 con presupuesto aprobado. Además, el equipo dedica 104 horas al mes a reconstruir a mano cifras que el sistema puede calcular solo. Con el scoring automático, cada lead llega con una nota de 0 a 100 y una categoría, de modo que la calidad por canal pasa a ser un dato medible y no una impresión.

**Impacto esperado.**

| Indicador | Hoy | A 6 meses | Variación |
|---|---:|---:|---:|
| Costo por lead calificado (CPL efectivo) | USD 41 | USD 27 | **−34 %** |
| Horas/mes en reportes manuales | 104 | < 8 | **−92 %** |
| Campañas con atribución de ingreso | 0 % | 100 % | — |
| Leads calificados sobre el total | n/d | ≥ 62 % | — |
| Presupuesto reasignable con evidencia | USD 0 | ~USD 1,450/mes | — |

### Guion de presentación (3 minutos)

1. «Hoy sabemos cuántos leads trae cada campaña. No sabemos cuántos *clientes* trae cada campaña. Son preguntas distintas y solo la segunda importa.» *(30 s)*
2. «La plataforma registra el UTM al entrar el lead y lo arrastra hasta el contrato firmado. Al cierre del mes se puede decir: esta campaña costó USD 3,200 y generó USD 14,400.» *(45 s)*
3. «Además, cada lead llega con una nota de 0 a 100. Eso convierte la *calidad* por canal en un número comparable, no en una opinión del área comercial.» *(40 s)*
4. «Y las 104 horas mensuales que hoy se van en armar reportes se reducen a menos de 8. Son 96 horas al mes para hacer campañas en lugar de hojas de cálculo.» *(35 s)*
5. «Con eso, estimamos bajar el CPL efectivo de USD 41 a USD 27 solo reasignando presupuesto hacia lo que ya funciona.» *(20 s)*

### Objeciones previstas

| Objeción | Respuesta |
|---|---|
| *«¿Y si el scoring se equivoca?»* | Se mide: el KPI K4 compara el score con el resultado real de cada lead cerrado. El objetivo es ≥ 78 %, y el umbral de aceptación del Sprint 3 es 70 %. Si no se alcanza, la rúbrica se ajusta — y la rúbrica la edita el negocio, no TI. |
| *«Ya tenemos Google Analytics.»* | Analytics mide comportamiento en el sitio y termina en la conversión del formulario. La atribución de *ingreso* requiere unir ese dato con el resultado comercial, que vive en otro sistema. Eso es precisamente lo que no existe hoy. |
| *«¿Tendremos que cambiar cómo etiquetamos las campañas?»* | Se mantiene el estándar UTM actual. El cambio es que ahora esos parámetros se persisten y se arrastran hasta el cierre, en lugar de perderse en el formulario. |

---

## I.3 Ventas / Gerencia Comercial

### Mensaje

**Qué se implementa.** Cada vendedor abre su panel y ve su lista de contactos ya ordenada por prioridad, con un resumen de dos líneas de lo que el cliente busca y una alerta cuando se acerca el límite de tiempo para responder. La asignación es automática y equilibrada entre los doce ejecutivos.

**Por qué se implementa.** Un vendedor de LeadSpark pierde una hora y media al día copiando datos, buscando correos y reconstruyendo con quién habló la semana pasada. Son 396 horas al mes en todo el equipo — el equivalente a 2.25 vendedores a tiempo completo dedicados a tareas administrativas. Al mismo tiempo, el contacto promedio recibe respuesta casi diez horas después de haber escrito, cuando la evidencia del sector B2B es consistente: responder dentro de los primeros cinco minutos multiplica varias veces la probabilidad de calificar la oportunidad. Hoy LeadSpark llega tarde a casi todas.

**Impacto esperado.**

| Indicador | Hoy | A 6 meses | Variación |
|---|---:|---:|---:|
| Tiempo medio de primera respuesta | 9 h 40 min | < 5 min | **−99 %** |
| Horas administrativas del equipo/mes | 396 | < 80 | **−80 %** |
| Horas de venta efectiva recuperadas/mes | — | +316 | **+1.8 vendedores sin contratar** |
| Tasa de conversión | 2.1 % | 3.8 % | **+81 %** |
| Contratos adicionales al año | — | +51 | ≈ USD 61,200 |
| Contactos perdidos por mes | 540 | < 90 | **−83 %** |

### Guion de presentación (3 minutos)

1. **Empezar por el vendedor, no por la gerencia.** «Cada uno de ustedes pierde una hora y media al día en tareas que no son vender. Eso es lo primero que esto arregla.» *(30 s)*
2. **Mostrar el panel, no describirlo.** Abrir el pipeline con datos reales y recorrer un lead de principio a fin. *(60 s)*
3. «El sistema les dice a quién llamar primero y por qué. No es una lista por orden de llegada: es una lista por valor potencial.» *(30 s)*
4. «La alerta de SLA no es para controlarlos. Es para que no se les pase un lead caliente mientras están en otra llamada.» *(30 s)*
5. «Con el mismo volumen de leads y el mismo equipo, estimamos 51 contratos más al año. Eso es comisión.» *(30 s)*

### Objeciones previstas

| Objeción | Respuesta |
|---|---|
| *«Esto es para controlarnos.»* | Es la objeción esperada y hay que abordarla de frente. El sistema registra lo que ya debería registrarse hoy y no se registra. La diferencia es que ahora el vendedor también se beneficia: no pierde leads, no duplica llamadas, y no tiene que acordarse de nada. El diseño apunta a que registrar sea *más rápido* que no registrar. |
| *«Yo ya tengo mi propio sistema que funciona.»* | Funciona para ese vendedor. No funciona cuando se va de vacaciones, cuando rota, o cuando el gerente necesita saber el estado del pipeline. La reasignación de cartera hoy toma uno o dos días; con la plataforma, quince minutos. |
| *«¿Voy a tener que llenar más formularios?»* | Menos. Hoy el vendedor copia datos a mano a una hoja. En la plataforma el lead ya llega completo y lo único que registra es el resultado de la llamada, en un clic. |
| *«¿Y si la IA califica mal y me manda leads malos primero?»* | La precisión se mide y se ajusta. Y el score es una recomendación visible, no una imposición: el vendedor puede ordenar como quiera. Pero durante las primeras semanas conviene probarlo — la medición del Sprint 3 decidirá si el número se muestra o no. |

---

## I.4 Operaciones / Customer Success

### Mensaje

**Qué se implementa.** Un proceso instrumentado de extremo a extremo: cada contacto tiene estado, responsable, cronómetro y bitácora completa. La detección de duplicados es automática y la revisión semanal de cinco horas desaparece.

**Por qué se implementa.** Hoy no existe un proceso que supervisar: existe una convención entre dieciocho personas sobre una hoja compartida. Cuando un cliente reclama que nadie lo contactó, no hay forma de verificarlo ni de desmentirlo. Cuando dos vendedores llaman al mismo prospecto, ambos se enteran durante la llamada. Y la depuración de duplicados consume cinco horas cada semana de trabajo puramente reactivo, que corrige errores en lugar de evitarlos.

**Impacto esperado.**

| Indicador | Hoy | A 6 meses | Variación |
|---|---:|---:|---:|
| Contactos duplicados | 11 % | < 1 % | **−91 %** |
| Horas/semana en depuración manual | 5 | 0 | **−100 %** |
| Cumplimiento del tiempo de respuesta comprometido | No medible | ≥ 95 % | — |
| Tiempo para investigar un reclamo | 2–4 horas | < 2 minutos | **−99 %** |
| Incidentes por datos sobrescritos | ~15/mes | 0 | **−100 %** |
| Tiempo de reasignación de cartera | 1–2 días | < 15 min | **−98 %** |

### Guion de presentación (3 minutos)

1. «Hoy Operaciones no supervisa un proceso: lo reconstruye cada semana. Cinco horas de depuración de duplicados es trabajo que no debería existir.» *(30 s)*
2. «La deduplicación tiene dos fases: una exacta, por correo y teléfono, y otra por similitud de nombre de empresa. Lo cierto se fusiona solo; lo ambiguo —menos del 4 % de los casos— llega a una cola de revisión.» *(45 s)*
3. «Cada lead tiene bitácora completa. Un reclamo que hoy toma dos horas investigar se resuelve en dos minutos.» *(40 s)*
4. «Y por primera vez se puede demostrar con datos que el proceso se está cumpliendo: el KPI de SLA se calcula solo.» *(35 s)*

### Objeciones previstas

| Objeción | Respuesta |
|---|---|
| *«¿Qué pasa con los duplicados que la máquina no detecte?»* | Para eso existe la banda de revisión (similitud 0.82–0.95). No desaparece el juicio humano: desaparece el trabajo mecánico de revisar los 3,000. El criterio de aceptación es detectar ≥ 98 % de los duplicados con cero falsos positivos en la fusión automática. |
| *«¿Vamos a perder el histórico de la hoja?»* | No. Se migran los ~40,000 registros con reporte de reconciliación registro a registro, y la hoja original se conserva en solo lectura durante 90 días. |
| *«¿Quién revisa la cola de duplicados ambiguos?»* | Operaciones, pero son menos de 120 casos al mes en lugar de 3,000, y con los dos registros lado a lado para comparar. Estimamos menos de 30 minutos semanales frente a las 5 horas actuales. |

---

## I.5 TI / Desarrollo

> **Único mensaje donde la terminología de ingeniería es apropiada.**

### Mensaje

**Qué se implementa.** Monolito modular en Next.js 15 + TypeScript estricto sobre PostgreSQL 16 gestionado, con Row Level Security activo y forzado en todas las tablas de negocio, autenticación con MFA TOTP, pipeline de CI/CD en GitHub Actions con 14 quality gates bloqueantes (ESLint, `tsc --noEmit`, Vitest con cobertura ≥ 80 %, prueba de aislamiento RLS, `npm audit`, CodeQL `security-extended`, gitleaks, Playwright) y observabilidad desde el día uno con Sentry y Better Stack. Despliegues atómicos con reversión del alias en menos de 30 segundos.

**Por qué se implementa.** El estado actual concentra tres clases de deuda: **riesgo operativo** (no hay respaldo controlado por LeadSpark, no hay entorno de pruebas, no hay forma de auditar accesos), **riesgo de seguridad** (datos personales de 40,000 titulares en una hoja compartida con enlaces activos para ex-colaboradores) y **carga reactiva** (20 horas al mes apagando incendios sobre fórmulas rotas y permisos mal configurados). Ninguna de las tres se resuelve mejorando la hoja de cálculo.

Las decisiones de arquitectura priorizan explícitamente la **mantenibilidad por un equipo pequeño** sobre la sofisticación: monolito modular en lugar de microservicios porque 2.5 personas no pueden operar un sistema distribuido; PostgreSQL estándar y Next.js desplegable en cualquier contenedor Docker para evitar cautiverio tecnológico; y RLS en el motor porque un error en una cláusula `WHERE` del backend —el fallo multi-tenant más frecuente que existe— no debe poder convertirse en una fuga de datos.

**Impacto esperado.**

| Indicador | Hoy | A 6 meses | Variación |
|---|---:|---:|---:|
| Lead time de despliegue (merge → producción) | ~14 días | < 1 día | **−93 %** |
| MTTR | ~6 h | < 30 min | **−92 %** |
| Tiempo de reversión ante incidente | n/d | < 30 s | — |
| Horas/mes de soporte reactivo | 20 | < 4 | **−80 %** |
| Cobertura de pruebas automatizadas | 0 % | ≥ 80 % (≥ 90 % dominio) | — |
| Vulnerabilidades críticas abiertas | No medido | 0 | — |
| Tasa de fallo en despliegues | n/d | < 15 % | — |
| Tiempo para responder una auditoría de cliente | 2–3 días | < 1 h | **−97 %** |

### Guion de presentación (3 minutos)

1. «El problema no es que el equipo use Excel. Es que no hay respaldo que controlemos nosotros, no hay auditoría de accesos, y 20 horas al mes se van en soporte reactivo.» *(30 s)*
2. «Stack: Next.js 15, TypeScript estricto, PostgreSQL en Supabase, Drizzle. Un repositorio, un lenguaje, tipos compartidos de extremo a extremo.» *(30 s)*
3. **El punto importante:** «RLS en la base de datos, no solo autorización en el backend. Si alguien olvida un `WHERE organizacion_id`, PostgreSQL lo detiene igual. Hay una prueba en CI que intenta exactamente ese ataque y falla el build si pasa.» *(50 s)*
4. «14 verificaciones bloqueantes en CI, seis minutos de pipeline. Si tarda más de diez, la gente lo elude.» *(30 s)*
5. «Despliegue atómico: promover es reapuntar un alias, revertir es reapuntarlo de vuelta. 30 segundos. Eso es lo que hace alcanzable un MTTR de 30 minutos sin tener que diagnosticar primero.» *(40 s)*

### Objeciones previstas

| Objeción | Respuesta |
|---|---|
| *«¿Por qué no microservicios?»* | Con 3,000 leads/mes no hay un problema de escala que resuelvan. Sí introducen latencia entre servicios, consistencia eventual, trazabilidad distribuida y N despliegues. Un equipo de 2.5 personas no lo sostiene. La modularidad se obtiene con fronteras de dominio en TypeScript puro. Si el volumen creciera 50×, extraer un módulo es un refactor acotado. |
| *«Supabase es dependencia de un proveedor.»* | Es PostgreSQL 16 estándar. Migrar es `pg_dump` y `pg_restore`. Lo mismo con Vercel: Next.js corre en cualquier contenedor Docker. Esa portabilidad es deliberada y es poder de negociación. |
| *«¿No es mucho proceso de CI para un equipo chico?»* | Seis minutos de pipeline frente a 20 horas mensuales de soporte reactivo. El proceso existe precisamente porque el equipo es chico: no hay margen para que un error llegue a producción y consuma un día en diagnosticarlo. |
| *«¿Por qué no un modelo de scoring propio?»* | Requiere ≥ 6 meses de datos etiquetados que hoy no existen, más infraestructura de entrenamiento (~USD 200/mes) y un perfil de ciencia de datos. Se reevalúa en fase 2, cuando la plataforma haya generado el conjunto de datos. |

---

## I.6 Legal / Protección de Datos

### Mensaje

**Qué se implementa.** Registro de consentimiento con finalidad y versión del texto legal aceptado, política de retención aplicada automáticamente por el sistema, bitácora inmutable de todo acceso a datos personales, y un portal público donde cualquier titular puede acceder, rectificar o solicitar la eliminación de sus datos.

**Por qué se implementa.** LeadSpark trata datos personales de aproximadamente 40,000 titulares sin poder acreditar la finalidad declarada, sin registro de consentimiento, sin plazo de conservación y sin mecanismo para atender los derechos ARCO. La Ley N.º 29733 contempla sanciones de hasta 100 UIT (aproximadamente USD 143,000). Más allá de la multa, la ausencia de estos controles ya está bloqueando oportunidades comerciales: los clientes corporativos exigen cuestionarios de seguridad que hoy no se pueden responder afirmativamente.

**Impacto esperado.**

| Indicador | Hoy | A 6 meses |
|---|---|---|
| Leads con consentimiento acreditable | 0 % | 100 % de los nuevos |
| Política de retención aplicada | No existe | Automática (24 meses sin interacción) |
| Tiempo de atención de una solicitud ARCO | No atendible | < 8 días hábiles |
| Bitácora de acceso a datos personales | No existe | Inmutable, retención de 12 meses |
| Inventario de encargados de tratamiento | No existe | Documentado con acuerdos vigentes |
| Riesgo esperado anual mitigado | USD 6,000 | Controlado |
| Capacidad de responder una fiscalización | Nula | < 1 hora |

### Guion de presentación (3 minutos)

1. «Hoy no podemos acreditar ante la autoridad ni la finalidad, ni el consentimiento, ni el plazo de conservación de 40,000 titulares.» *(30 s)*
2. «El consentimiento se registra con la versión exacta del texto legal que el titular aceptó, la fecha y la IP. Si el texto cambia, los consentimientos anteriores siguen refiriéndose a su versión.» *(40 s)*
3. **El punto clave:** «La retención no depende de que alguien recuerde purgar. Es una tarea programada que se ejecuta sobre una fecha calculada. El cumplimiento se ejecuta; no se recuerda.» *(40 s)*
4. «La bitácora es inmutable por permisos de base de datos, no por convención. Un intento de borrar un registro falla con error.» *(30 s)*
5. «Y esto deja de ser un costo de conformidad: es lo que nos permite responder afirmativamente los cuestionarios de seguridad que hoy nos bloquean cuentas corporativas.» *(20 s)*

### Objeciones previstas

| Objeción | Respuesta |
|---|---|
| *«¿Qué pasa con los 40,000 registros históricos que no tienen consentimiento?»* | Es un punto a resolver con criterio legal durante el Sprint 5. Las opciones son: campaña de re-consentimiento sobre los contactables, anonimización de los no contactables, o conservación bajo interés legítimo acotado con plazo. La plataforma soporta las tres; la decisión es jurídica, no técnica. |
| *«¿La anonimización es reversible?»* | No. Se anulan nombre, correo, teléfono, mensaje e IP de forma irreversible, y se conservan score, categoría, estado y fechas para la analítica agregada. Es la razón por la que la política de retención se revisa antes de activarse en producción. |
| *«¿Qué pasa si un proveedor cloud sufre una brecha?»* | Están inventariados como encargados de tratamiento con sus acuerdos. El plan de respuesta a incidentes incluye plantilla de comunicación al titular y plazo de notificación a la autoridad. |

---

## I.7 Tabla resumen transversal

| Stakeholder | Métrica principal | De | A | Mensaje en una frase |
|---|---|---|---|---|
| **Dirección General** | ROI año 1 | — | **514 %** | La inversión se paga con lo que hoy se pierde en ocho semanas. |
| **Marketing** | CPL efectivo | USD 41 | **USD 27** | Dejamos de optimizar por cantidad de leads y empezamos a optimizar por ingresos. |
| **Ventas** | Tiempo de primera respuesta | 9 h 40 min | **< 5 min** | El equipo recupera el equivalente a casi dos vendedores de tiempo completo. |
| **Operaciones** | Duplicados | 11 % | **< 1 %** | Pasamos de corregir errores a impedir que ocurran. |
| **TI** | MTTR | ~6 h | **< 30 min** | Cualquier error en producción se revierte en treinta segundos. |
| **Legal** | Riesgo esperado anual | USD 6,000 | **Controlado** | El cumplimiento se ejecuta solo, y además vende. |

---

## I.8 Principios de comunicación aplicados

| Principio | Aplicación |
|---|---|
| **Un lenguaje por audiencia** | Solo la ficha de TI usa terminología de ingeniería. En las demás, un término técnico es un error de comunicación — «Row Level Security» no significa nada para el CEO; «sus datos no son visibles para otra empresa aunque haya un error de programación» sí. |
| **La cifra antes que la solución** | Cada mensaje abre con el costo del problema, no con la descripción de la plataforma. Nadie compra una solución antes de reconocer el problema. |
| **Beneficio individual antes que beneficio organizacional** | Especialmente con Ventas: «menos trabajo administrativo y más comisiones» convence; «mejor trazabilidad del pipeline» no. |
| **Métricas cuantificables siempre** | Todo mensaje incluye línea base, meta y variación porcentual. «Mejorará la eficiencia» no es un impacto; «−80 % en horas administrativas» sí. |
| **Las objeciones se anticipan, no se esquivan** | La objeción «esto es para controlarnos» se aborda de frente en la ficha de Ventas, porque evitarla la convierte en resistencia silenciosa — el riesgo RA1, el de mayor exposición del proyecto. |
| **Prudencia en las cifras** | Se usa el escenario base (recuperación del 65 %) y se declara el escenario pesimista. Prometer el escenario optimista destruye credibilidad al primer mes de medición. |
