# ADR-001 - Biological time and permanent death

This decision supersedes the previous Genesis time and diet rules.

- 24 hours of active real time equals 10 biological years.
- Biological acceleration: 3650x.
- Each simulation tick represents five biological minutes.
- Full experiment: 1,051,200 ticks.
- Pausing freezes biological time.
- No simulation time is skipped to compensate for downtime.
- Death is permanent within the original run.
- Reproduction creates new identities.
- Extinct colonies cannot return within the same run.
- Alpha starts fully herbivorous.
- Beta starts fully carnivorous.
- Gamma starts with equal herbivorous and carnivorous populations.
- Blood owns simulation state.
- Godot renders state but does not govern biological rules.
- Ollama provides proposals; Blood validates every action.

The current executable verifies time conversion only.
The scheduler, life cycle, persistence and intelligence integration
remain implementation tasks.