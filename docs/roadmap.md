# Roadmap

Fases de la migración. Cada fase se trabaja con issues en el Project "Migración finance-app a AWS". Estado al 2026-12-09.

## Fase 0: preparación (hecha)
Limpieza antes de tocar AWS.
- API: Node 24 LTS y build de la imagen en CI, sin password por defecto de la base en producción, docs al día y sin datos reales.
- Frontend: CI con type-check, tests y build; docs históricas archivadas.
- Tests: credenciales y topología del VPS fuera de la doc pública; fechas de los builders independientes del mes.
- Escaneo de secretos (gitleaks) en los repos.

## Fase 1: cimientos de AWS
- [x] Organización, cuenta `finanzas-staging` y acceso por Identity Center ([ADR 0002](adr/0002-cuentas-y-acceso.md)).
- [x] Alerta del 50 % del presupuesto y Cost Anomaly Detection. Configuradas a mano en la consola de la cuenta de administración (pendiente opcional: pasarlas a Terraform).
- [x] Bootstrap de Terraform: bucket de estado y bloqueo. Aplicado en `finanzas-staging` y con su propio estado migrado al bucket ([infra/bootstrap](../infra/bootstrap/README.md)).
- [x] CI de Terraform (`fmt`, `validate`, `plan`) y despliegue con OIDC de GitHub ([ADR 0007](adr/0007-ci-terraform-con-oidc.md)). El plan corre en cada PR; el apply es manual y pide aprobación en el environment `staging`.
- [ ] CloudTrail y restricción de regiones.

## Fase 2: red y base de datos
- [ ] Spike de base de datos ([ADR 0003](adr/0003-base-de-datos.md)).
- [ ] VPC con subredes privadas, sin NAT.
- [ ] Base de datos en staging y migraciones desde el pipeline.
- [ ] Una única fuente de verdad para el esquema (hoy: `init.sql`, migraciones y `sync`).

## Fase 3: API
- [ ] Adaptador para Lambda y pool de 1 conexión.
- [ ] API Gateway (HTTP API) y variables de entorno desde Terraform ([ADR 0004](adr/0004-computo-y-entrada.md), [ADR 0005](adr/0005-red-sin-nat-y-secretos.md)).
- [ ] Pipeline de despliegue de la API.

## Fase 4: schedulers y cotización
- [ ] EventBridge Scheduler, reintentos y DLQ ([ADR 0006](adr/0006-schedulers.md)).
- [ ] Lambda de cotización fuera de la VPC.
- [ ] Alarmas de CloudWatch.

## Fase 5: staging completo
- [ ] Frontend de staging apuntando a la API de AWS.
- [ ] Tests Playwright contra staging en AWS.
- [ ] Medición de costos, arranques en frío y reanudación de la base. Documentar.

## Fase 6: producción
- [ ] Cuenta `finanzas-prod` y permisos con sesión corta.
- [ ] Migración de datos, cambio de DNS y plan de vuelta atrás.
- [ ] Apagar el VPS.

## Fase 7: contenido
- [ ] Posts de LinkedIn y videos de YouTube con la arquitectura, los costos y la forma de trabajar con IA.
