# CLAUDE.md

Guía para agentes de IA que trabajan en este repo. Mantenerla corta: el detalle vive en `docs/`.

## Qué es este repo
Terraform y documentación para migrar la app de gastos a AWS. Índice: [docs/README.md](docs/README.md). Decisiones: [docs/adr/](docs/adr/README.md). Avance: [docs/roadmap.md](docs/roadmap.md).

## Reglas
- Idioma de docs, commits y PRs: español (voseo en explicaciones).
- Rama por cambio (`feature/`, `fix/`, `docs/`, `chore/`) y PR con `gh`. Nunca commitear a `main` ni mergear.
- Una decisión de arquitectura nueva = un ADR (copiar `docs/adr/0000-plantilla.md`) antes del código.
- Terraform: los agentes corren `fmt`, `validate` y `plan`. No hacen `apply` ni `destroy`; eso va por CI o lo hace Fran.
- Antes de crear recursos con costo, estimar el costo mensual en el PR y revisar el presupuesto.
- Etiquetar todo recurso con `project=finanzas`, `env=<staging|prod>` y `managed_by=terraform`.
- Sin secretos, IDs de cuenta, emails ni estado en el repo (el repo es público). Los secretos viven en variables de GitHub Actions o en la cuenta de AWS.
- Credenciales: perfil SSO (`aws sso login --profile finanzas-staging`). Nunca access keys de larga duración.
- **Modo tutor**: Fran está aprendiendo Terraform y AWS. Antes de escribir código nuevo, explicar el concepto en pocas líneas; comentar el HCL bloque por bloque; decir qué hace cada comando antes de que lo corra y qué salida esperar; avanzar en pasos chicos y verificables. Preferir nombres claros a atajos ingeniosos.
- Cada sesión importante termina con una entrada en `docs/log.md`.

## Cuentas AWS
Organización con una cuenta de administración (sin recursos) y una cuenta por app/ambiente. Ver [ADR 0002](docs/adr/0002-cuentas-y-acceso.md).
