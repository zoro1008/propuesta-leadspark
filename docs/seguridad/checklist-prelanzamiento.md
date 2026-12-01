# Anexo E — Checklist de Pre-lanzamiento

**Ningún ítem es opcional para el GO-LIVE.** Cada uno requiere una evidencia adjunta y un responsable que firma. El checklist se completa durante el Sprint 6 y se presenta a Dirección General como condición de aprobación del lanzamiento.

| Leyenda | |
|---|---|
| ☐ | Pendiente |
| ☑ | Verificado con evidencia adjunta |
| **Resp.** | Rol responsable de verificar y firmar |

---

## 1. HTTPS / TLS

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 1.1 | TLS 1.3 obligatorio | Ningún protocolo anterior a TLS 1.2 habilitado | Captura de SSL Labs | TI | ☐ |
| 1.2 | Redirección HTTP → HTTPS | `curl -I http://app.leadspark.pe` devuelve 301 | Salida de curl | TI | ☐ |
| 1.3 | HSTS con preload | Cabecera `Strict-Transport-Security: max-age=31536000; includeSubDomains; preload` | Salida de curl | TI | ☐ |
| 1.4 | Calificación SSL Labs A+ | Informe de SSL Labs sin advertencias | Informe PDF | TI | ☐ |
| 1.5 | Certificado con renovación automática | Gestionado por Cloudflare/Vercel, sin intervención manual | Configuración | TI | ☐ |
| 1.6 | Sin contenido mixto | Ningún recurso cargado por HTTP en páginas HTTPS | Consola del navegador | TI | ☐ |

---

## 2. Gestión de secretos

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 2.1 | Cero secretos en el repositorio | `gitleaks detect --source . --log-opts="--all"` sin hallazgos sobre el historial completo | Salida de gitleaks | DevSecOps | ☐ |
| 2.2 | Secret Scanning con push protection | Activado en la configuración del repositorio | Captura de GitHub | DevSecOps | ☐ |
| 2.3 | Secretos en GitHub Environments | Ninguna credencial en variables de repositorio; todas en Environments con revisores | Captura de configuración | DevSecOps | ☐ |
| 2.4 | Secretos de Vercel cifrados y por entorno | Valores distintos en producción, preview y desarrollo | Captura de configuración | TI | ☐ |
| 2.5 | Rotación trimestral documentada | Procedimiento escrito con calendario y responsable | Documento de procedimiento | TI | ☐ |
| 2.6 | Rotación ejecutada antes del GO-LIVE | Todas las credenciales usadas en desarrollo han sido rotadas | Registro de rotación | TI | ☐ |
| 2.7 | Inventario de credenciales | Lista completa: proveedor, propósito, propietario, última rotación | Documento de inventario | TI | ☐ |

---

## 3. Variables de entorno

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 3.1 | Validación con Zod al arranque | La aplicación **no inicia** si falta una variable requerida (prueba ejecutada) | Log de arranque fallido | TI | ☐ |
| 3.2 | `.env.example` sin valores reales | Solo marcadores de posición | Revisión del archivo | TI | ☐ |
| 3.3 | `.env*` en `.gitignore` | Excepto `.env.example` | Revisión del archivo | TI | ☐ |
| 3.4 | **Ninguna variable sensible con prefijo `NEXT_PUBLIC_`** | Verificación automatizada en CI (job 1) pasa en verde | Log de CI | DevSecOps | ☐ |
| 3.5 | Inspección manual del bundle del cliente | Búsqueda de patrones de clave en `.next/static` sin resultados | Salida de grep | DevSecOps | ☐ |
| 3.6 | `service_role` confinado a trabajos de sistema | Verificación automatizada en CI pasa en verde | Log de CI | DevSecOps | ☐ |

---

## 4. Control de acceso

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 4.1 | **RLS activo en el 100 % de las tablas de negocio** | Consulta sobre `pg_tables` con `rowsecurity = true` en todas | Salida SQL | TI | ☐ |
| 4.2 | **Prueba automatizada de aislamiento entre organizaciones** | `pnpm test:rls-isolation` en verde en CI | Log de CI | DevSecOps | ☐ |
| 4.3 | Prueba manual de IDOR | Con el token de la org. A, `GET /api/v1/leads/{id-de-org-B}` devuelve 404 | Captura de la petición | DevSecOps | ☐ |
| 4.4 | Matriz de permisos por rol documentada | Los 5 roles con sus permisos explícitos por recurso | Documento de matriz | TI | ☐ |
| 4.5 | Matriz de permisos probada | Un caso de prueba por celda de la matriz | Reporte de pruebas | QA | ☐ |
| 4.6 | Identificadores UUIDv4, no secuenciales | Revisión del esquema: ninguna PK expuesta es `serial` | Esquema SQL | TI | ☐ |
| 4.7 | Rol `comercial` ve solo su cartera | Verificado a nivel de **API**, no solo de interfaz | Captura de la petición | QA | ☐ |
| 4.8 | Revisión de accesos previa al lanzamiento | Lista de usuarios activos revisada; ex-colaboradores desactivados | Acta firmada | Operaciones | ☐ |

---

## 5. Autenticación segura

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 5.1 | MFA TOTP obligatorio para `admin` y `gerente` | Un usuario `admin` sin MFA no puede iniciar sesión (probado) | Captura del intento | TI | ☐ |
| 5.2 | Contraseña mínima de 12 caracteres | Política aplicada en el formulario y en el servidor | Captura del rechazo | TI | ☐ |
| 5.3 | Contraseñas contrastadas contra HaveIBeenPwned | Una contraseña comprometida conocida es rechazada | Captura del rechazo | TI | ☐ |
| 5.4 | Rotación de *refresh token* | Cada refresco invalida el token anterior | Log de sesión | TI | ☐ |
| 5.5 | Expiración de sesión a 8 horas | Sesión inactiva expira y exige reautenticación | Prueba documentada | QA | ☐ |
| 5.6 | Bloqueo tras 5 intentos fallidos | Sexto intento devuelve 429 con `Retry-After` | Captura de la respuesta | QA | ☐ |
| 5.7 | Cierre de sesión invalida el token del servidor | El token no sirve tras el logout | Prueba documentada | QA | ☐ |
| 5.8 | OAuth Google restringido al dominio corporativo | Una cuenta Gmail personal no puede registrarse | Captura del rechazo | TI | ☐ |
| 5.9 | Mensajes de error sin enumeración de usuarios | «Credenciales inválidas» idéntico para usuario inexistente y contraseña errónea | Captura | TI | ☐ |

---

## 6. Protección contra XSS

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 6.1 | CSP con *nonce* por petición | Cabecera presente; `script-src` sin `unsafe-inline` ni `unsafe-eval` | Salida de curl | TI | ☐ |
| 6.2 | CSP incluye `object-src 'none'` y `frame-ancestors 'none'` | Revisión de la cabecera | Salida de curl | TI | ☐ |
| 6.3 | Saneamiento con DOMPurify en entrada | Toda entrada de texto libre pasa por el saneador | Revisión de código | TI | ☐ |
| 6.4 | `dangerouslySetInnerHTML` prohibido | Regla de ESLint activa que falla el build (probada) | Log de CI | DevSecOps | ☐ |
| 6.5 | **Las 10 cargas útiles XSS se renderizan como texto** | Suite de pruebas E2E en verde | Reporte de Playwright | QA | ☐ |
| 6.6 | Cookies `HttpOnly`, `Secure`, `SameSite=Lax` | Inspección de las cookies de sesión | Captura del navegador | TI | ☐ |
| 6.7 | Nombres de archivo adjunto saneados | Un archivo llamado `<img onerror=...>.pdf` se muestra como texto | Prueba documentada | QA | ☐ |

---

## 7. Protección contra SQL Injection

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 7.1 | Consultas parametrizadas exclusivamente | Ningún uso de `sql.raw()` sin revisión documentada | Revisión de código | TI | ☐ |
| 7.2 | Regla de ESLint contra *template literals* en `sql` | Activa y fallando el build (probada) | Log de CI | DevSecOps | ☐ |
| 7.3 | **`ORDER BY` y filtros validados con lista blanca** | Todos los campos ordenables declarados en un `z.enum` | Revisión de código | TI | ☐ |
| 7.4 | Término de búsqueda de `pg_trgm` parametrizado | No se interpola en `similarity()` | Revisión de código | TI | ☐ |
| 7.5 | **Las 8 cargas útiles de inyección no alteran la consulta** | Suite de pruebas E2E en verde | Reporte de Playwright | QA | ☐ |
| 7.6 | Usuario de aplicación sin `DROP`/`TRUNCATE`/`ALTER` | Consulta de permisos sobre el rol | Salida SQL | TI | ☐ |
| 7.7 | CodeQL sin alertas de inyección | Panel de seguridad de GitHub limpio | Captura del panel | DevSecOps | ☐ |

---

## 8. Rate Limiting

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 8.1 | Endpoint público: 5/min por IP | La sexta petición devuelve 429 | Captura de la respuesta | QA | ☐ |
| 8.2 | Endpoint público: 100/h por organización | Verificado con prueba de carga | Reporte de carga | QA | ☐ |
| 8.3 | Endpoint público: 20/h por dominio de correo | Verificado con prueba | Reporte | QA | ☐ |
| 8.4 | Login: 5 intentos / 15 min | Verificado | Captura | QA | ☐ |
| 8.5 | API autenticada: 300/min por usuario | Verificado | Captura | QA | ☐ |
| 8.6 | Exportación: 500 por operación, 2,000/día por usuario | Verificado | Captura | QA | ☐ |
| 8.7 | Respuesta 429 incluye `Retry-After` | Inspección de la cabecera | Salida de curl | TI | ☐ |
| 8.8 | Cloudflare Turnstile activo en el widget | Validación del token del lado del servidor (probada) | Captura | TI | ☐ |
| 8.9 | Honeypot activo | Un envío con el campo oculto completado se descarta | Prueba documentada | QA | ☐ |
| 8.10 | **Límite de gasto diario de IA como circuito de corte** | Superado el umbral, la calificación se suspende y la ingesta continúa | Prueba documentada | TI | ☐ |

---

## 9. CORS

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 9.1 | Lista blanca explícita de orígenes | Solo `app.leadspark.pe` y `staging.leadspark.pe` | Revisión de configuración | TI | ☐ |
| 9.2 | **Nunca `Access-Control-Allow-Origin: *` en endpoints autenticados** | Verificado en todos los endpoints de la API | Salida de curl | TI | ☐ |
| 9.3 | `Allow-Credentials: true` solo para orígenes permitidos | Un origen no autorizado no recibe la cabecera | Captura | TI | ☐ |
| 9.4 | Métodos restringidos | Solo GET, POST, PATCH, DELETE según el recurso | Respuesta OPTIONS | TI | ☐ |
| 9.5 | Cabeceras permitidas restringidas | Lista explícita, no comodín | Respuesta OPTIONS | TI | ☐ |
| 9.6 | El widget embebible usa origen propio controlado | El endpoint del widget valida el dominio de incrustación | Revisión de código | TI | ☐ |

---

## 10. Logging

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 10.1 | Log de auditoría de todo acceso a datos personales | SELECT, INSERT, UPDATE, DELETE y EXPORT registrados | Muestra de la tabla | Legal | ☐ |
| 10.2 | **`UPDATE` y `DELETE` revocados sobre `log_auditoria`** | Un intento explícito desde el rol de aplicación falla | Salida SQL del error | TI | ☐ |
| 10.3 | Registro incluye usuario, IP, acción, tabla, registro y marca de tiempo | Revisión del esquema y de una muestra | Muestra | Legal | ☐ |
| 10.4 | Enmascaramiento de PII en logs de aplicación | Ningún correo ni teléfono completo en Sentry o Better Stack | Muestra de logs | TI | ☐ |
| 10.5 | Retención de 12 meses con purga automática | Tarea programada configurada y probada | Configuración del job | TI | ☐ |
| 10.6 | Toda exportación registrada en `exportacion` | Usuario, filtros, cantidad, IP y marca de agua | Muestra | Operaciones | ☐ |
| 10.7 | Los logs no contienen secretos | Revisión de muestra de 500 líneas | Muestra | DevSecOps | ☐ |

---

## 11. Monitoreo

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 11.1 | Sentry capturando errores de servidor y cliente | Error de prueba visible en el panel | Captura | TI | ☐ |
| 11.2 | Alertas de Sentry enrutadas a Slack | Alerta de prueba recibida | Captura de Slack | TI | ☐ |
| 11.3 | Comprobación de disponibilidad cada 60 s desde 3 regiones | Configurado en Better Stack | Captura | TI | ☐ |
| 11.4 | Alerta por tasa de error > 1 % | Configurada y probada | Captura | TI | ☐ |
| 11.5 | Alerta por latencia p95 > 1 s | Configurada | Captura | TI | ☐ |
| 11.6 | **Alerta por gasto de IA sobre el umbral diario** | Configurada y probada | Captura | TI | ☐ |
| 11.7 | **Alerta por desviación > 3σ en el volumen horario de ingesta** | Configurada (detección de ataque de spam) | Captura | TI | ☐ |
| 11.8 | Alerta por fallo de trabajo de Inngest | Configurada | Captura | TI | ☐ |
| 11.9 | Alerta por incumplimiento de SLA agregado < 90 % | Configurada | Captura | Operaciones | ☐ |
| 11.10 | Página de estado pública | Operativa | URL | TI | ☐ |

---

## 12. Backups

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 12.1 | Respaldo automático diario activo | Configuración de Supabase Pro | Captura | TI | ☐ |
| 12.2 | Retención de 7 días confirmada | Listado de respaldos disponibles | Captura | TI | ☐ |
| 12.3 | Recuperación a un punto en el tiempo (PITR) habilitada | Configuración | Captura | TI | ☐ |
| 12.4 | **Prueba de restauración ejecutada y documentada** | Restauración completa sobre instancia desechable | Acta de la prueba | TI | ☐ |
| 12.5 | **RPO ≤ 24 h verificado** | El último respaldo tiene menos de 24 h | Salida de la verificación | TI | ☐ |
| 12.6 | **RTO ≤ 4 h verificado** | La restauración completa tardó menos de 4 h | Cronometraje documentado | TI | ☐ |
| 12.7 | Verificación semanal automatizada | Job `verificar-respaldo` en verde | Log de CI | DevSecOps | ☐ |
| 12.8 | Respaldo previo a cada despliegue de producción | Paso presente en `cd-production.yml` | Log de workflow | DevSecOps | ☐ |
| 12.9 | Procedimiento de restauración documentado | Runbook paso a paso | Documento | TI | ☐ |

---

## 13. Escaneo de dependencias

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 13.1 | Dependabot activo con agrupación semanal | Configuración `dependabot.yml` | Archivo | DevSecOps | ☐ |
| 13.2 | `npm audit --audit-level=high` bloqueante en CI | Job 4 de `ci.yml` en verde | Log de CI | DevSecOps | ☐ |
| 13.3 | Cero vulnerabilidades altas o críticas abiertas | Panel de Dependabot limpio | Captura | DevSecOps | ☐ |
| 13.4 | Excepciones documentadas con justificación y fecha de revisión | Archivo `.auditignore` revisado | Archivo | TI | ☐ |
| 13.5 | CodeQL en cada PR y diario sobre `main` | Workflows configurados y en verde | Log de CI | DevSecOps | ☐ |
| 13.6 | gitleaks en CI y en pre-commit | Configurado | Log de CI | DevSecOps | ☐ |
| 13.7 | Revisión de licencias sin incompatibilidades | Job de licencias en verde | Log de CI | TI | ☐ |
| 13.8 | **OWASP ZAP baseline en cada despliegue a staging** | Workflow configurado | Log de CI | DevSecOps | ☐ |
| 13.9 | **OWASP ZAP full scan semanal sin hallazgos altos** | Informe del último escaneo | Informe HTML | DevSecOps | ☐ |
| 13.10 | `pnpm-lock.yaml` versionado y verificado | `--frozen-lockfile` en CI | Log de CI | DevSecOps | ☐ |

---

## 14. Cumplimiento normativo (Ley N.º 29733)

> Dominio adicional, no exigido explícitamente en el enunciado del checklist pero necesario para el GO-LIVE dado el tratamiento de datos personales.

| # | Control | Criterio de verificación | Evidencia | Resp. | Estado |
|---|---|---|---|---|:-:|
| 14.1 | Registro de consentimiento con finalidad y versión del texto legal | Muestra de la tabla `consentimiento` | Muestra | Legal | ☐ |
| 14.2 | Política de retención aplicada automáticamente | Job de retención probado sobre datos de prueba | Log del job | Legal | ☐ |
| 14.3 | Portal de derechos ARCO operativo | Flujo completo probado extremo a extremo | Grabación de la prueba | Legal | ☐ |
| 14.4 | SLA de atención de solicitudes ARCO definido | 8 días hábiles documentados y con responsable | Procedimiento | Legal | ☐ |
| 14.5 | Enlace de baja en todo correo saliente | Verificado en los 5 tipos de correo | Capturas | Legal | ☐ |
| 14.6 | Banco de datos personales inscrito | Constancia de inscripción | Constancia | Legal | ☐ |
| 14.7 | Inventario de encargados de tratamiento | Supabase, Vercel, Anthropic, Resend con acuerdos vigentes | Documento | Legal | ☐ |
| 14.8 | Política de privacidad publicada y vigente | URL accesible desde el formulario | URL | Legal | ☐ |
| 14.9 | No se solicitan ni almacenan datos sensibles | Revisión del esquema y de los formularios | Revisión | Legal | ☐ |
| 14.10 | Plan de respuesta a brechas con plazo de notificación | Runbook con árbol de escalamiento | Documento | Legal | ☐ |

---

## Acta de aprobación del GO-LIVE

| Rol | Nombre | Dominios que firma | Fecha | Firma |
|---|---|---|---|---|
| Tech Lead | | 1, 2, 3, 4, 5, 6, 7, 9, 10, 12 | | |
| DevSecOps | | 2, 3, 4, 6, 7, 8, 13 | | |
| QA | | 4, 5, 6, 7, 8 | | |
| Operaciones | | 4, 10, 11 | | |
| Legal / Protección de Datos | | 10, 14 | | |
| Gerencia de TI | | Todos (revisión final) | | |
| **Dirección General** | | **Aprobación del GO-LIVE** | | |

**Condición de aprobación:** 100 % de los ítems en estado ☑ con evidencia adjunta, y cero hallazgos críticos o altos abiertos en el informe de pruebas de penetración.
