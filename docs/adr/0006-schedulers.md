# 0006. Schedulers con EventBridge

- Estado: Propuesto
- Fecha: 2026-12-03

## Contexto
La API usa `node-cron` dentro del proceso: generación diaria de gastos (00:05), cotización (00:00), reintentos cada 15 minutos, monitoreo cada hora, optimización cada 6 horas y mantenimiento diario. La cola de reintentos vive en memoria, así que se pierde si el proceso se reinicia.

## Decisión propuesta
- **EventBridge Scheduler** dispara la generación diaria y la cotización, en horario de Argentina.
- Los reintentos se delegan en la política de reintentos del scheduler y una cola de errores (SQS, DLQ). Eso reemplaza la cola en memoria y mejora la durabilidad.
- El monitoreo, la optimización y el mantenimiento en memoria se eliminan en Lambda. Su valor pasa a métricas y alarmas de CloudWatch.
- La generación es idempotente por el índice único `idx_gastos_unique_origen_fecha` (migración 029) y la lógica de catch-up, así que un reintento no duplica gastos.

## Consecuencias
- Hay que adaptar la salida de `executeIntelligentGeneration` para que corra por evento y no por cron.
- Se necesita una alarma sobre la DLQ para enterarse de fallas.
