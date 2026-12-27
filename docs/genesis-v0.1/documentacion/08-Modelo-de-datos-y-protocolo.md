# F1-T08 — Modelo de datos y protocolos

**Project Kirara · Genesis · 0.1**

## Persistencia
Cada world describe una configuración de experimento. Cada run tiene semilla, versión de reglas, RNG, versión del motor/modelo y origen opcional de bifurcación. Cada checkpoint contiene bytes de estado completo canónico, hash SHA-256 y tick. IDs internos de colonias y organismos son enteros por run; JSON los limita a 2^53−1 (rango seguro). Semillas u64 se codifican en cadena decimal y validan además rango numérico en Blood. El ledger guarda eventos secuenciales con tick. Las proyecciones indexables (colonias y organismos) son históricas, no segunda fuente de verdad.

```mermaid
erDiagram
    WORLD ||--o{ RUN : contiene
    RUN ||--o{ COLONY : tiene
    COLONY ||--o{ ORGANISM : pertenece
    RUN ||--o{ CHECKPOINT : guarda
    RUN ||--o{ EVENT : registra
    EVENT ||--o| DECISION : explica
    RUN ||--o{ METRIC : resume
    RUN ||--o{ RUN : origina
```

Ver datos/schema.sql, esquema de arranque ejecutable. No incluye archivos de usuario ni DB prellenada. C# administra conexión SQLite exclusiva para escritura, usa parámetros SQL, PRAGMA foreign_keys=ON en cada conexión y transacciones. WAL para lector/inspector y escritor único si se verifica en disco local, busy_timeout acotado. No guardar cada posición por tick en tabla por organismo: estado completo en checkpoint periódico (cada 100 ticks y guardado manual), ledger de decisiones/intervenciones y eventos relevantes, métricas agregadas por tick/intervalo. Guardar todos los eventos del intervalo, proyecciones y checkpoint juntos en una transacción; no emitir éxito hasta COMMIT. Si no se guarda, el cambio permanece volátil y la UI lo distingue. El usuario puede recuperar último checkpoint confirmado. Mantener logs completos para replay; si se podan, marcar ejecución como replay incompleto. Respetar presupuesto de disco; advertir y detener guardados en error, no borrar sin autorización.

Al hacer fork, crear nuevo run, registrar (source_run_id, source_tick) apuntando a checkpoint existente; copiar estado, proyecciones y configuración; cancelar solicitudes IA pendientes del run anterior y generar nuevas solo en modo live. Comparar por tick, no por hora. El restore valida SHA, versión, configuración y todas las invariantes antes de devolver estado; no cargar SQL o código de un archivo importado no confiable. Proteger contra tamaños fuera de límite; exportación CSV/JSON de métricas es explícita. No almacenar prompts privados ni credenciales.

## IPC NDJSON (versión 1)
Proceso Blood persistente, pipe stdin/stdout UTF-8 (una línea JSON por mensaje, LF o CRLF), stderr logs. No shell. Mensajes máximos 1 MiB de bytes UTF-8, leer por chunks delimitando antes de deserializar; JSON profundo >32 niveles rechazar; campos desconocidos rechazados, schema_version exacta. Secuencia monotónica por emisor y correlación request_id en comandos/respuestas. Dos direcciones asíncronas y un escritor de stream por proceso; buffers acotados, salida de snapshot sustituible por el último mientras eventos y respuestas no pueden perderse silenciosamente. Si la cola de eventos no admite mensajes, pausar de forma visible antes de perder datos. Handshake obligatorio antes de crear/restore. UI lanza proceso con ruta validada, timeout hello 5 s y detecta EOF; fallback de render no altera estado.

| Dirección | Tipo | Función |
|---|---|---|
| UI -> motor | hello | negociar versión e identidad de cliente |
| motor -> UI | hello_ack | versión y capacidades |
| UI -> motor | command | create, play, pause, step, speed, intervention, save, restore, shutdown, set_provider |
| motor -> UI | ack | aceptación/rechazo correlacionado; no confirma guardado SQLite |
| motor -> UI | snapshot | estado de vista en tick |
| motor -> UI | event | resultado reglado, métricas o decisión |
| motor -> UI | decision_request | contexto una colonia, plazo lógico |
| UI -> motor | decision_proposal | respuesta del modelo o status invalid/timeout/unavailable |
| motor -> UI | checkpoint | segmentos base64 de estado canónico |
| UI -> motor | checkpoint_restore | envío de segmentos verificados antes del comando restore |
| motor -> UI | error | fallo tipado, no texto de excepción sin filtrar |

El esquema contratos/protocol.schema.json provee envoltura y discriminación por tipo con payloads estructurados. El modelo utiliza contratos/ai-proposal.schema.json; world config tiene esquema propio. Validaciones adicionales: identidad y dirección del remitente, límite de colonias/total células, posición en mapa, referencias y orden de eventos, decisiones expiradas, estrategia/objetivo coherente, no duplicados. Los ejemplos son fixtures de mensajes individuales, agrupados para ilustrar el intercambio; no representan un replay completo ni mensajes del producto ejecutado. El snapshot prioriza las baldosas con recursos visibles/activas, ordena por coordenada y marca food_tiles_truncated si supera 4096; el detalle del mapa requerirá paginación o teselas en fase 3. Handshake versión incorrecta -> error fatal y cerrar proceso; comando inválido -> ack rechazado y conservar estado. Rechazar restore incompleto o hash erróneo.

### Checkpoints segmentados
Como una línea IPC está limitada a 1 MiB y checkpoint puede alcanzar 64 MiB, fragmentar bytes en bloques de hasta 500000 bytes crudos, codificar base64 estándar (sin saltos), numerados 0..chunk_count-1, total_size<=64 MiB, hash SHA-256 de bytes completos, mismo run, tick y transfer_id. Rechazar duplicados, ausencia de segmento, tamaño discordante, timeout y hash incorrecto; no aplicar parcial. C# solo confirma persistencia tras reconstruir y COMMIT; ack de save significa solicitud aceptada, no éxito de almacenamiento. Para restore, enviar segmentos primero; motor valida y acepta restore con transfer_id, en pausa, antes de cambiar estado. Los campos hash del snapshot y checkpoint representan estado canónico; la vista puede omitir detalles. La codificación canónica y algoritmo exacto se congelan en fase 2.

## Ejemplos y QA
El script validate_design.py valida JSON Schema, ejemplos positivos y negativos, integridad relacional, rechazo de enlaces cruzados, atomicidad básica y cobertura de requisitos. No simula organismos ni reemplaza los tests de producto.
