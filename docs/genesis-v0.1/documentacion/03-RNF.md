# F1-T03 — Requerimientos no funcionales

**Project Kirara · Genesis · 0.1 · 26/12/2026**

Estado: especificación propuesta; pruebas de producto pendientes. Los umbrales son objetivos, no resultados.

Los criterios de rendimiento se ratificarán con hardware de referencia (propuesta: CPU x64 de 6 núcleos, 16 GiB RAM, GPU compatible con Godot, SSD; modelo y driver registrados). No es requisito mínimo certificado.

| ID | Módulo | Requisito | Criterio de aceptación | Prioridad |
|---|---|---|---|---|
| RNF-001 | Plataforma | Windows 11 x64 nativo, sin WSL ni contenedores como requisito. | Instalar en Windows 11 limpio y ejecutar prueba end-to-end; Windows 10 no comprometido. | M |
| RNF-002 | Arquitectura | Blood es única autoridad de tiempo y estado biológico. | Prueba de contrato demuestra que UI no modifica estado excepto mediante comandos. | M |
| RNF-003 | Rendimiento | Referencia propuesta: 100 organismos, 5 colonias, 10 ticks/s a 1x. | Medir 10 minutos; p95 tick <= 50 ms, sin pérdida de ticks; hardware y configuración registrados. | M |
| RNF-004 | Rendimiento | Objetivo de 60 FPS a 1920x1080 con arte de beta. | p95 frame <= 20 ms y mediana FPS >= 58 durante ensayo de 10 min; separar render y motor. | M |
| RNF-005 | Rendimiento | La inferencia no bloquea simulación ni hilo UI. | Deshabilitar respuesta de modelo 30 s; ticks siguen y UI responde. | M |
| RNF-006 | Rendimiento | Memoria limitada: presupuesto inicial 1 GiB motor+UI, modelo separado. | Medir RSS/working set en prueba de 30 min; medir pico IA aparte; revisar umbral con hardware. | M |
| RNF-007 | Rendimiento | Cola de decisiones máximo 5 pendientes, una por colonia; una en ejecución. | Carga saturada nunca rebasa límites; solicitudes caducadas liberadas. | M |
| RNF-008 | Reproducibilidad | Orden de resolución, RNG y serialización estables dentro de versión. | Dos replays offline de 1000 ticks concuerdan hash por tick. | M |
| RNF-009 | Integridad | Variables biológicas no negativas, recursos y población acotados. | Prueba generativa de 10 000 ticks y varias semillas sin ruptura de invariantes. | M |
| RNF-010 | Integridad | Checkpoint atómico con hash y validación de formato. | Interrumpir escritura; último commit válido permanece disponible. | M |
| RNF-011 | Integridad | Clave foránea y aislamiento de ejecución. | Intentar enlace cruzado entre runs; SQLite lo rechaza. | M |
| RNF-012 | Seguridad | No dar herramientas de sistema, red externa ni instrucciones arbitrarias al LLM. | Inyectar comandos/rutas en respuesta; validar rechazo y ausencia de efectos externos. | M |
| RNF-013 | Seguridad | IPC con límites de tamaño, tipos, versiones y timeouts. | Mensajes ilegibles, sobredimensionados o versión incompatible se rechazan. | M |
| RNF-014 | Privacidad | Sin cuenta ni telemetría obligatoria; IA usa loopback. | Prueba sin Internet tras instalar componentes; tráfico de app no sale de máquina. | M |
| RNF-015 | Resiliencia | Ollama opcional, degradación visible y recuperable. | Apagar y reactivar servicio; fallback y reentrada en siguiente solicitud válida. | M |
| RNF-016 | Resiliencia | Fallo de motor nunca se presenta como éxito ni altera guardado válido. | Matar motor en guardado; recuperación y aviso de error. | M |
| RNF-017 | Usabilidad | Controles de tiempo, selección y creación visibles sin consola. | 5 usuarios de prueba completan crear/pausar/guardar sin asistencia en <= 5 min (meta). | M |
| RNF-018 | Accesibilidad | Roles/colonias distinguibles sin depender exclusivamente del color. | Revisión escala de grises, teclado y contraste de controles. | M |
| RNF-019 | Mantenibilidad | Separación módulos mundo, organismos, colmena, protocolo, persistencia y render. | Revisión de dependencias y tests de cada módulo; ningún ciclo de capas. | M |
| RNF-020 | Compatibilidad | Versionar toolchain, reglas, esquema IPC y formato de guardado. | Fixture de versión anterior se migra explícitamente o rechaza con mensaje. | M |
| RNF-021 | Observabilidad | Log estructurado con tick, tipo, run y resultado; sin razonamientos privados. | Inspección de log en errores y decisiones; stderr no rompe stdout IPC. | M |
| RNF-022 | Distribución | Dependencias y licencias inventariadas; paquetes sin binarios no verificados. | Auditar manifest, checksums y notices antes de distribuir. | M |
| RNF-023 | Datos | Límite de entrada JSON 1 MiB y checkpoint 64 MiB para beta. | Enviar entrada de límite+1 byte; rechazo antes de deserializar. Checkpoint mayor no se guarda. | M |
| RNF-024 | Calidad | Beta bloqueada si hay pérdida de datos, corrupción de estado, fuga entre colonias o fallos críticos. | Matriz QA revisada y cero incidencias bloqueantes abiertas. | M |

No se incorporan cuentas, compra/venta, acceso del agente al sistema operativo ni simulación científica validada. Cualquier ampliación requiere ajuste de criterios y presupuesto.
