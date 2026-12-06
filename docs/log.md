# Bitácora

Una entrada por sesión de trabajo, la más reciente arriba.

## 2026-12-06
- PR #1 mergeado. Se propone el módulo `infra/bootstrap` (bucket del estado) con README paso a paso y una guía básica de Terraform. Terraform v1.17.3 instalado en la Mac de Fran.
- Se decide cerrar (sin mergear) el PR #6 viejo de la API: su contenido ya estaba en master. Lo cierra Fran.
- No se pudo correr `terraform validate` desde la sesión de Claude (sin acceso al registro de Terraform): se valida en la Mac de Fran.

## 2026-12-03
- Se crea el repo y la estructura inicial: README, `CLAUDE.md`, ADRs 0001 a 0006, roadmap.
- Se revisaron los schedulers de la API: solo la generación diaria y la cotización consultan la base; reintentos, monitoreo y mantenimiento usan estado en memoria.
- Decisiones tomadas por Fran: Terraform; API Gateway como entrada; secretos por variables de entorno cargadas desde Terraform.

## 2026-12-02
- Organización de AWS, cuenta `finanzas-staging` e IAM Identity Center configurados; acceso por CLI con SSO verificado.
- Fase 0 mergeada en los repos de la API, el frontend y los tests (ver [roadmap](roadmap.md)).
