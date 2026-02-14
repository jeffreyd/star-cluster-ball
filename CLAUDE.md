# Star Cluster Ball — Claude Code Context

## What This Is

A mobile Godot 4.6 game implementing Star Cluster Ball (Xing Luo Qiu), a two-player tabletop game played on an inclined surface. Players push balls into Star Plate scoring zones. See `rules.rtf` for the original rules and `PLAN.md` for implementation details.

## Project Structure

```
project.godot          # Godot project config (4.6, mobile renderer)
scenes/
  main.tscn            # Main scene: table, walls, star plates, HUD, title screen
  ball.tscn            # Ball prefab (RigidBody2D + Visual + CollisionShape2D)
  star_plate.tscn      # Star Plate prefab (Area2D + CollisionShape2D + Label)
scripts/
  game_manager.gd      # Autoload singleton — scores, combos, match state, turn tracking
  main.gd              # Scene controller — title → play → halftime → game over
  table.gd             # Draws table surface, rails, star zones, serve line via _draw()
  ball.gd              # Ball physics: incline force, knockoff detection, snap/unsnap
  ball_visual.gd       # Draws ball circle with highlight/outline via _draw()
  star_plate.gd        # Area2D: detects balls entering, snaps to slots, triggers scoring
  shot_controller.gd   # Touch/mouse slingshot input, spawns balls, settle detection
  hud.gd               # Score display, timer countdown, combo/full star popups
  title_screen.gd      # Title screen with Play button
```

## Key Architecture Decisions

- **GameManager is an autoload singleton** registered in project.godot. All scripts reference it as `GameManager.*`.
- **Incline is simulated** with a constant downward force (`apply_central_force`) — not real gravity. Default gravity is disabled (`gravity_scale = 0`). Rolling friction uses Godot's built-in `linear_damp`.
- **Snapped balls are frozen** (`freeze = true`). Since frozen RigidBody2D nodes don't participate in physics collisions, moving balls manually detect overlap with snapped balls in `_check_snapped_ball_collisions()` and trigger `_handle_knockoff()`.
- **Scoring is incremental** — points are added to running totals on each ball placement. Full Star bonus doubles the zone total tracked in `zone_points_scored`.
- **All visuals are programmatic** — no image assets. Table and balls use `_draw()`. This is intentional for now; Phase 8 covers adding proper art.

## House Rules (Not in Official Rules)

These were decided during development to fill gaps in the English-language ruleset:
- Star Plate capacity: **4 balls** each
- Full Star Bonus: **double** the total points in that zone (not "+X or double")
- Combo scoring: requires **successive turns** by the same player in the same zone
- Combo bonus starts at **n=2** (first ball gets base points only)
- Number of balls: **unlimited** (constrained only by the 12-minute clock)
- Players **can knock opponent balls out** of Star Plates

## Physics Tuning

If balls feel wrong, these are the key values to adjust:
- `ball.gd:INCLINE_FORCE` (60.0) — how hard balls slide back down
- `ball.gd:linear_damp` (0.5) — rolling friction (higher = more friction)
- `shot_controller.gd:MAX_POWER` (2000.0) — maximum shot impulse
- `shot_controller.gd:POWER_SCALE` (8.0) — drag distance to power multiplier

## Current Status

Phases 1-7 are complete. The game is fully playable with all core mechanics working. Phase 8 (visual polish, sound, mobile export) is not started. See `PLAN.md` for the full checklist.

## Godot Version

Godot 4.6 stable. On macOS, the editor is at `/Applications/Godot*.app/Contents/MacOS/Godot`. Headless validation: `Godot --headless --path . --import`.

## Gotchas

- Godot 4.6 is strict about type inference. If indexing untyped arrays (like the `const` arrays in game_manager.gd), you must explicitly type the variable: `var x: int = ARRAY[i]`, not `var x := ARRAY[i]`.
- The `_draw()` approach in `table.gd` and `ball_visual.gd` means these nodes need `queue_redraw()` if their visual state changes at runtime.
- Scene UIDs in `.tscn` files (like `uid://star001`) were hand-written. Godot tolerates them but may log warnings. They get replaced with proper UIDs when Godot re-saves the scenes.
