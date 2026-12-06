# 0002. Cuentas AWS y acceso con Identity Center

- Estado: Aceptado
- Fecha: 2026-12-03

## Contexto
Una sola persona, varias apps a futuro. Se busca aislamiento, sin claves de larga duración, y costos separados por app.

## Decisión
- **AWS Organizations** con una cuenta de administración que no aloja recursos (solo facturación, Organizations e Identity Center).
- **Una cuenta de miembro por app y ambiente**: `finanzas-staging` ahora; `finanzas-prod` al migrar producción.
- **IAM Identity Center** como único acceso diario, instancia de una sola región (Ohio, `us-east-2`) y sin réplica, para no pagar una clave KMS propia. El usuario IAM clásico queda solo como respaldo, sin access keys.
- Permission set `AdministratorAccess` con sesión de 12 horas en staging; en prod, un permission set aparte con sesión corta.
- Root: MFA y sin access keys. No se usa en el día a día.
- Presupuesto mensual con alertas (50 %, 80 %, pronóstico 100 %) y Cost Anomaly Detection.

## Consecuencias
- La región de Identity Center no se puede cambiar sin recrearlo. Es independiente de la región de las cargas de trabajo.
- Los agentes de IA trabajan con un perfil de solo lectura o de `plan`; el `apply` va por CI con OIDC de GitHub (pendiente en la fase 1).
