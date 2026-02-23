# AeroFighters Clone (Godot 4) — Tarea SHMUP

# Integrantes del equipo:
- Anduaga Nieblas Sebastian
- Atondo Ojeda  Dario Alejandro
- Montaño Gastelum Jose Antonio
- Salcido Gutiérrez Daniel Antonio
- Vallejo Leyva Marcos

# Proyecto mínimo tipo **Aero Fighters (AeroFighters)** para cumplir:
- Selección de nave (2 opciones).
- HUD con **Score** y **Vidas**.
- 1 nivel con spawner y dificultad incremental.
- Controles básicos tipo SHMUP.

## Requisitos
- Godot 4.x (probado con escenas/texto para 4.x)

## Controles
- Mover: Flechas o WASD (acciones `ui_*`)
- Disparar: Z o Espacio (`shoot`)
- Pausa: Esc (`pause`)
- En overlay: Enter (reiniciar), Backspace (menú)

## Estructura
- `scenes/menu.tscn` Selección de nave e inicio.
- `scenes/game.tscn` Nivel principal + HUD.
- `scenes/player.tscn` Nave del jugador.
- `scenes/enemy.tscn` Enemigo base.
- `scenes/player_bullet.tscn`, `scenes/enemy_bullet.tscn` Balas.
- `scripts/game_state.gd` Autoload con score/vidas/selección.
- `scripts/game.gd` Spawner, HUD, pausa, game over.
- `scripts/player.gd` Movimiento + disparo + invulnerabilidad corta.
- `scripts/enemy.gd` Movimiento + disparo + puntos.
- `scripts/starfield.gd` Fondo simple con estrellas.

## Ajustes rápidos
- Vidas iniciales: `scripts/game_state.gd` (`lives = 3`)
- Cadencia/velocidad de naves: `scripts/player.gd`
- Dificultad/spawn: `scripts/game.gd` (`spawner.wait_time`, niveles)
