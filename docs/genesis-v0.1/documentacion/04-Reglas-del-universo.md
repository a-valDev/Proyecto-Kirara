# F1-T04 — Reglas físicas y biológicas

**Project Kirara · Genesis · 0.1 · Diseño de reglas v1**

## Modelo de mundo
El hábitat es un rectángulo cerrado de 256 × 256 unidades por defecto (configurable 64–1024 por eje), dividido en baldosas lógicas para indexación espacial, no para restringir movimiento. Posiciones en enteros, escala 1000 milésimas por unidad. No hay gravedad ni reproducción sexual en la primera versión. No se simula química real: energía y biomasa son magnitudes abstractas. Límites de versión inicial: 100 organismos vivos, cinco colonias; estos límites se incrementarán solo con mediciones. Recursos vegetales y restos se representan por cantidad en celdas del mapa, no como nodos individuales de Godot.

| Parámetro | Inicial | Restricción |
|---|---:|---|
| ticks por segundo a 1x | 10 | fijo para rules-v1 |
| límite población | 100 | 1–100 |
| límite colonias | 5 | 1–5 |
| energía máxima de célula | 1000 | entero |
| salud máxima | 100 | entero |
| velocidad base | 500 | 0–1000 milésimas/tick |
| alcance sensor | 8000 | 1000–16000 milésimas |
| mordida/comida | 20 | 1–40 unidades/tick |
| coste metabolismo | 2 | 1–5 unidades/tick |
| daño ataque | 5 | 1–10 salud/tick |
| coste ataque | 10 | 5–20 energía |
| coste desplazamiento | 1 | 0 si no se mueve |
| madurez | 100 | ticks |
| edad límite | 6000 | ticks desde nacimiento |
| umbral reproducción | 700 | energía antes de reproducción |
| coste reproducción | 400 | 200 para hijo, 200 disipadas |
| enfriamiento reproducción | 150 | ticks |
| regeneración vegetal | 1 | 0–5/celda/tick |
| capacidad vegetal | 100 | unidades/celda |
| temperatura | 20 | índice 0–40 abstracto |
| vida de señal | 30 | ticks |
| cadáver | 50 | máximo biomasa reciclada, decayendo 1/tick |

Las constantes de velocidad, daños y sensores se parametrizan por genoma dentro de los rangos anteriores; valores iniciales de umbral y coste no cambian en rules-v1 salvo evolución explícita en una versión posterior. Temperaturas fuera de 10–30 aumentan metabolismo en 1. El coste por movimiento se paga antes del movimiento y ataque antes del ataque. Saturar sumas de energía/salud al máximo; registrar energía excedente como disipación. Si una acción no dispone de presupuesto energético, no se ejecuta. Metabolismo impagable consume la energía restante y resta 1 de salud. Cadáver = min(50, energía residual); el resto se disipa. Biomasa restante no es materia física real.

## Ciclo autoritativo
El estado al final de tick T se denomina S(T). Aplicar a S(T) para obtener S(T+1):
1. Aceptar comandos humanos/decisiones ya validados de la cola en el límite de tick; las intervenciones se ordenan por secuencia de admisión. Seleccionar órdenes vigentes.
2. Construir percepción local sobre snapshot postintervención, indexado por celdas (uniform grid), con orden por ID.
3. Elegir una intención por organismo: huir, acercarse, comer, atacar, transportar, compartir, reproducir o esperar. Movimiento puede acompañar huida/acercamiento; comer/atacar solo se realiza si el objetivo está al alcance en resolución.
4. Resolver movimiento y coste; limitar coordenadas al mapa. Si posición propuesta se solapa con radio de otro organismo ya resuelto o inicial aún no resuelto, rechazar movimiento; no teletransportar. Resolver recursos/ataques por ID creciente, revalidando que actor y objetivo sigan vivos. Ataques prohibidos contra aliados o misma colonia. Daño no crea energía.
5. Aplicar metabolismo, edad y temperatura; retirar muertos de salud cero/edad límite, registrar restos. Un muerto no actúa ni se reproduce; identidad nunca retorna.
6. Reproducción asexual: adulto vivo, energía >=700, cooldown vencido, espacio y capacidad disponibles; ubicar hijo en primer punto libre de lista de desplazamientos fijos, debitar 400, crear 200 de energía. Si no hay espacio no debitar. Resolver por ID creciente.
7. Regenerar plantas hasta capacidad y decaer restos; actualizar señales, métricas y sucesión.
8. Confirmar S(T+1), log de eventos, hash y publicación snapshot. Atender guardados únicamente en fronteras de tick.

La energía no es sistema cerrado: regeneración y aportes de usuario son fuentes explícitas, metabolismo y pérdidas son sumideros. Consumo transfiere cantidad del recurso a célula (sin duplicación); si la célula no tiene capacidad, no extrae el excedente. Ataques letales producen restos al retirar al muerto. El rol cazador tiene prioridad de ataque, pero solo dietas carnívora/omnívora pueden atacar en rules-v1.

## Determinismo
RNG inicial PCG32 especificado y congelado con vectors de prueba antes de producción; semilla decimal u64 en texto (evita pérdida JSON). RNG por mundo, consumo por orden estable, no por threads. IDs monotónicos en ámbito run, comparados como enteros. Usar enteros y aritmética comprobada; para distancias comparar cuadrados en u64. No usar hora de sistema ni iteración de hash maps como orden lógico. Interpolación gráfica flotante jamás vuelve al motor. Hash canónico SHA-256 del estado de simulación ordenado (no incluye tiempos de pared ni run ID); guardar versión de RNG, cursor ID, parámetros, señales, cooldowns, órdenes, relaciones, memoria validada y estado completo.

Para replay registrar intervenciones y decisión normalizada realmente aplicada con tick y secuencia, incluso fallback. En replay no invocar LLM y no usar latencias reales. Pausa congela tiempo lógico; un paso manual permite exactamente un tick. Velocidad afecta solo temporización, no fórmula.

## Relaciones
Neutral por defecto. Alianza bilateral mediante dos solicitudes vigentes validadas de colmenas conocidas; si se rompe, pasa a neutral en siguiente frontera. Conflicto unilateral sobre colonia conocida; no supone ataque automático. Señales son valores de catálogo (food, danger, rally) con posición, colonia y expiración. Otras colonias pueden percibir señal en alcance, pero no leer memoria privada. La extinción de todas las colonias no termina la sesión; usuario observa o crea otro experimento.

## Invariantes de aceptación
- 0 <= energía <= 1000, 0 <= salud <= 100; recursos >= 0; población <= límite.
- Cada ID único y toda célula viva pertenece a una colonia existente.
- Suma de transferencias por tick no supera cantidad original; verificar entradas/salidas contables.
- Dos actores no se adjudican la misma comida; una muerte emite un solo evento.
- Si una célula nace, su padre existe en historial y el nacimiento ocurrió después del fundador.
- Si se alcanza límite o falta espacio, no se crea ni cobra un nacimiento.
- Cualquier modificación de estado tiene causa reglada o evento de usuario registrado.
