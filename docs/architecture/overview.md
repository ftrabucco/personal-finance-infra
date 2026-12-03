# Arquitectura propuesta

Estado: propuesta, sujeta a los ADR 0003 y 0004. El frontend sigue en Vercel.

```mermaid
flowchart LR
  U[Usuario] --> V[Vercel · Next.js]
  V --> G[API Gateway · HTTP API]
  subgraph VPC["VPC · subredes privadas · sin NAT Gateway"]
    L[Lambda API<br/>Express 5 · Node 24]
    D[(PostgreSQL<br/>RDS o Aurora)]
    L --> D
  end
  G --> L
  S[EventBridge Scheduler<br/>+ DLQ] -->|generar gastos| L
  S -->|cada día| F[Lambda cotización<br/>fuera de la VPC]
  F -->|internet| X[DolarAPI / BCRA]
  F -.->|Invoke · red interna de AWS| L
```

## Piezas
- **Lambda API**: la API actual (Express + Sequelize) con un adaptador para Lambda. Pool de 1 conexión y migraciones fuera del arranque.
- **API Gateway (HTTP API)**: entrada pública, con límite de peticiones y dominio propio.
- **Base de datos**: PostgreSQL en subredes privadas. RDS o Aurora con pausa, a definir en el spike ([ADR 0003](../adr/0003-base-de-datos.md)).
- **EventBridge Scheduler**: reemplaza a `node-cron`. Reintentos y cola de errores propios ([ADR 0006](../adr/0006-schedulers.md)).
- **Lambda de cotización**: fuera de la VPC para tener internet sin NAT ([ADR 0005](../adr/0005-red-sin-nat-y-secretos.md)).

## Qué no cambia
Frontend en Vercel, esquema de datos, lógica de negocio (estrategias de generación de gastos) y tests Playwright contra staging.
