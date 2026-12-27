# F1-T05 — Organismos, roles, genoma y diseño visual

**Project Kirara · Genesis · 0.1**

## Modelo conceptual
Un organismo tiene ID estable, colonia, dieta, rol, posición, radio, velocidad, energía, salud, edad, generación, padre opcional, genoma, estado de acción, memoria sensorial limitada y cooldown. Dieta determina qué puede comer; rol determina prioridades (no concede permisos nuevos). Una colonia puede contener varias dietas.

| Dieta | Fuente de energía | Limitación | Silueta visual original |
|---|---|---|---|
| Herbívora | materia vegetal | no atacar | cuerpo oval con 2 lóbulos internos |
| Carnívora | restos de presas | no consumir plantas | cuerpo triangular flexible con borde dentado |
| Omnívora | ambas | mismas restricciones de alcance | cuerpo redondeado con 3 extensiones |

| Rol | Prioridad local | Identificador adicional |
|---|---|---|
| Reina lógica (queen) | coordinar/memoria, sobrevivir | halo segmentado |
| Explorador (scout) | explorar zonas desconocidas y señalar | doble antena |
| Recolector (forager) | encontrar y trasladar recursos | saco translúcido |
| Guardia (guard) | patrullar zona/huir ante daño | anillo corto |
| Cazador (hunter) | rastrear presa elegible | dos marcas de punta |
| Reproductor (breeder) | buscar condiciones de reproducción | dos núcleos visibles |
| Reparador (repair) | repartir energía a miembros débiles | cruz orgánica |

Todos envejecen y se reproducen asexualmente si cumplen reglas. Rol reproductor prioriza esa intención, pero no exclusividad. Rol reparador transfiere energía; en rules-v1 no regenera salud mágicamente. La reina es un rol asociado a un organismo vivo, pero coordinación/memoria pertenecen a la colonia. Al morir, siguiente célula viva con mayor salud y después menor ID asume el rol en frontera de tick; si cero miembros, colonia extinta sin reina. Orden estratégica no permite alterar dieta, genoma ni identidad. Cambio de rol por orden validada y registrado, no de reina por orden arbitraria.

## Genoma
Rasgos iniciales: speed (0–1000), sensor (1000–16000), metabolism (1–5), bite (1–40), attack (1–10), attack_cost (5–20). Radio por dieta (propuesta 700/900/800 milésimas). En fase 4, cada rasgo tiene 5% de probabilidad de mutación independiente por nacimiento; paso entero +/- max(1, floor(5% del rango)) con clamp. Dieta heredada sin mutación en rules-v1; rol inicial forager o hunter según dieta. Registrar padre e ID de genoma, mutaciones y tick. No dar bonificación por ser colonia de usuario.
 
### Neuroevolución (fase 4)
Red individual pequeña 12 entradas normalizadas -> 8 ocultas -> 8 salidas de acción. Entradas: energía, salud, edad, alimento/dirección local, amenaza/dirección local, densidad, señal, orden, cooldown, temperatura (vectores codificados como dirección escalar donde aplique). Ocho puntuaciones para catálogo de intenciones; desempate por índice. Para reproducibilidad usar pesos enteros cuantizados en [-127,127], activación clamp, productos acumulados en i64, no floats dependientes de hardware. La red se evalúa localmente en Blood; no llama al LLM. Implementar primero política de reglas y después comparar con red usando mismas semillas. Mutar pesos con RNG versionado; no cambiar ambas políticas en mitad de replay sin evento de versión. No prometer aprendizaje real hasta comparar cohortes y tasas de supervivencia.

## Diseño 2D a medida
Vista cenital, microscopio oscuro con capas de textura, membranas semitransparentes, núcleos, partículas ambientales discretas y luces suaves. Evitar simular forma de células reales con precisión científica. Arte propio: paleta fondo #0B1720 / #102A36; materia #4C946C; señales #D2B36C; alerta #D66870; colores de colonia distintivos y marcas de forma. No copiar assets de otros juegos.

| Entregable posterior | Especificación |
|---|---|
| atlas | PNG transparente, sprites 96×96 px, margen de 4 px; atlas <=2048 px, pivote central |
| capas | cuerpo, núcleo, marca rol, contorno selección, VFX separados |
| animaciones | idle 6 frames, move 8, feed 6, hit 4, divide 8, death 8; 8–12 fps visuales |
| entorno | tile 128 px, tres variantes, recursos vegetales/restos, niebla/partículas |
| shaders | membrana animada por tiempo gráfico; no altera colisiones ni decisiones |
| interface | pantalla creación, mundo central, controles inferiores, inspector lateral plegable, gráfico de métricas |
| fuente | archivo Krita .kra o SVG fuente propio de cada recurso + export PNG, licencia y autoría |

Godot: Camera2D y coordenadas convertidas desde milésimas, Node2D para pequeña escala; considerar MultiMeshInstance2D por dieta/material si profiling demuestra necesidad; no dibujar texto individual de cada célula por defecto. Renderizar a partir de dos snapshots y su interpolación, manteniendo exactitud de selección contra snapshot más reciente. Reducción de efectos y animaciones en preferencias. Ningún recurso visual se produce todavía en fase 1; esto es un brief y criterio de aceptación para fase 3.

## Escenario inicial reproducible
Mapa 256×256, 3 colonias de 20 células, 6 zonas de alimento, mismas condiciones por zona. Cada colonia inicia con reina, 3 exploradores, 8 recolectores o cazadores según dieta, 4 guardias, 2 reproductores y 2 reparadores. Fundadores con energía 600 y salud 100. Semilla 42. El usuario puede modificar población y dietas antes de iniciar. La distribución y reglas de zona se definirán en configuración versionada; el fixture en ejemplos usa este escenario.
