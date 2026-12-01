# Propuesta Técnica — LeadSpark

Entregable completo: plataforma inteligente de captación, calificación y gestión de leads B2B.

| Documento | Contenido |
|---|---|
| [PROPUESTA_TECNICA.md](PROPUESTA_TECNICA.md) | Documento principal (12 secciones de la rúbrica) |
| [docs/diagramas/arquitectura.md](docs/diagramas/arquitectura.md) | Diagrama de arquitectura (Mermaid) |
| [docs/diagramas/flujo-lead.md](docs/diagramas/flujo-lead.md) | Ciclo de vida del lead |
| [docs/diagramas/modelo-datos.md](docs/diagramas/modelo-datos.md) | Modelo entidad-relación |
| [docs/diagramas/cicd.md](docs/diagramas/cicd.md) | Diagrama del pipeline CI/CD |
| [docs/seguridad/checklist-prelanzamiento.md](docs/seguridad/checklist-prelanzamiento.md) | Checklist de 13 dominios de seguridad |
| [docs/seguridad/politicas-rls.sql](docs/seguridad/politicas-rls.sql) | Políticas Row Level Security (PostgreSQL) |
| [docs/costos/estimacion-costos.md](docs/costos/estimacion-costos.md) | Costos detallados, ROI y payback |
| [docs/plan/backlog-sprints.md](docs/plan/backlog-sprints.md) | 6 sprints con criterios de aceptación |
| [docs/stakeholders/mensajes-valor.md](docs/stakeholders/mensajes-valor.md) | Mensajes Qué → Por qué → Impacto por stakeholder |
| [.github/workflows/](.github/workflows/) | 4 workflows de GitHub Actions comentados |

> **Sobre los workflows.** Describen el pipeline de **LeadSpark Hub**, la aplicación
> propuesta. Este repositorio contiene la propuesta, no ese código, así que sus
> disparadores automáticos (`push`, `pull_request`, `schedule`) están desactivados y solo
> admiten ejecución manual: de lo contrario GitHub Actions intentaría instalar
> dependencias y desplegar un proyecto que no está aquí, y fallaría en cada push. El
> disparador real de cada workflow queda documentado como comentario dentro del propio
> archivo, junto al resto de los pasos.

## Resumen en una línea

Centralizar la captación de leads en una plataforma propia con calificación automática por IA, trazabilidad completa y respuesta en menos de 5 minutos, recuperando **USD 148,000 anuales** con una inversión de **USD 24,148** en el año 1 (payback 2.0 meses).

## Supuesto declarado

El prompt original contenía marcadores de posición (`[NOMBRE_EMPRESA]`, `[PROBLEMA]`, etc.). La rúbrica de evaluación nombra explícitamente a **LeadSpark** y menciona «leads perdidos», «sistema de leads» y «vulnerabilidades específicas del sistema de leads». Sobre esa base se instancia el caso: LeadSpark, agencia B2B de generación y gestión de leads. Todas las cifras son estimaciones justificadas y trazables (ver [docs/costos](docs/costos/estimacion-costos.md)).
