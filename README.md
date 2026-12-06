# personal-finance-infra

Infraestructura como código para migrar mi app de gastos (API Node.js + Next.js) desde un VPS de 15 USD/mes a AWS, con Terraform, de forma segura y con los costos medidos.

> Estado: en planificación. Todavía no hay recursos desplegados. Ver [docs/roadmap.md](docs/roadmap.md).

## Qué hay acá

| Tema | Dónde |
|---|---|
| Índice de la documentación | [docs/README.md](docs/README.md) |
| Arquitectura propuesta | [docs/architecture/overview.md](docs/architecture/overview.md) |
| Decisiones (ADR) | [docs/adr/](docs/adr/README.md) |
| Fases y avance | [docs/roadmap.md](docs/roadmap.md) |
| Bitácora de trabajo | [docs/log.md](docs/log.md) |

## Repos relacionados

- [personal-finance-api-nodeJS](https://github.com/ftrabucco/personal-finance-api-nodeJS): API Express 5 + Sequelize + PostgreSQL.
- [personal-finance-frontend](https://github.com/ftrabucco/personal-finance-frontend): Next.js, desplegado en Vercel.
- [personal-finance-test-automation](https://github.com/ftrabucco/personal-finance-test-automation): tests Playwright (API y UI) que validan staging.

## Cómo se trabaja

- Cada cambio va en una rama y un PR; nada se mergea sin revisión.
- Las decisiones de arquitectura se escriben como ADR antes de implementarse.
- Los recursos de AWS se crean solo con Terraform. `terraform plan` puede correrlo cualquiera (incluidos los agentes de IA); `apply` va por CI.
- Nunca se versionan secretos, estado de Terraform, ni archivos `.tfvars`.
