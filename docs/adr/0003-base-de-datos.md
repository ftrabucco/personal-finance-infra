# 0003. Base de datos: RDS o Aurora con pausa

- Estado: Propuesto, a definir con un spike
- Fecha: 2026-12-03

## Contexto
La app usa PostgreSQL 15 con Sequelize y tiene 3 usuarios. El cómputo con Lambda cuesta casi nada a este volumen, así que la base define el costo mensual. Hoy el VPS cuesta 15 USD/mes.

## Opciones consideradas
1. **RDS PostgreSQL chico** (clase burstable), siempre prendido. Costo fijo y predecible. Precio sin verificar.
2. **Aurora Serverless v2 con capacidad mínima 0 ACU (pausa automática)**. Según la documentación de AWS: requiere PostgreSQL 15.7 o superior, pausa después de 5 minutos sin conexiones como mínimo, y reanuda en unos 15 segundos (30 o más si estuvo pausada más de un día). Pausada no cobra cómputo, pero sí almacenamiento.
3. Base fuera de AWS (por ejemplo un plan gratuito de un proveedor externo). Se descarta como objetivo del proyecto, pero queda como referencia de costo.

## Qué impide la pausa en Aurora
Una conexión abierta, aunque esté inactiva; RDS Proxy; y consultas frecuentes con la Data API.

## Uso real de la base (revisado en el código de la API)
- Tareas que tocan la base: generación diaria de gastos (00:05), actualización de la cotización (00:00) y las generaciones manuales que dispare un usuario, además del uso normal de la app.
- Los reintentos (cada 15 min), el monitoreo (cada hora), la optimización (cada 6 h) y el mantenimiento operan sobre estado en memoria y no consultan la base. En Lambda no tienen sentido, porque la memoria no persiste entre invocaciones ([ADR 0006](0006-schedulers.md)).
- Riesgo a controlar: un entorno de Lambda "caliente" puede dejar una conexión abierta del pool y mantener despierta a Aurora. Hay que cerrar la conexión al final de cada invocación o usar un tiempo de inactividad corto.

## Spike (criterios)
1. Cotizar RDS chico y Aurora (almacenamiento más ACU-horas esperadas) en la calculadora de AWS, anotando fecha y región.
2. Crear una Aurora con pausa en staging y medir el tiempo de reanudación real y cuánto tarda en pausarse con la API.
3. Verificar que Sequelize reconecta bien tras la pausa (reintentos y tiempo de espera de conexión mayor a 15 s).
4. Decidir y actualizar este ADR.

## Consecuencias
Si Aurora tarda demasiado en reanudar para la primera visita del día, se evalúa RDS chico, o mantener una capacidad mínima distinta de cero.
