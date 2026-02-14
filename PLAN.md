# Star Cluster Ball — Mobile Godot Game Plan

## Overview

A 2D mobile implementation of Star Cluster Ball (Xing Luo Qiu) using Godot 4.6. Two players take turns on the same device (pass-and-play), pushing balls up an inclined table into Star Plate scoring zones. The game uses Godot's physics engine to simulate the inclined surface, ball collisions, and displacement.

---

## Phase 1: Project Setup & Table Layout — DONE

- Godot 4.6 project targeting mobile (portrait 720x1280)
- Main scene with 2D playing field drawn via `_draw()` in `table.gd`
- Green felt surface with brown wooden rails
- 4 `StaticBody2D` walls (top, bottom, left, right)
- 3 Star Plates placed on the upper portion of the table:
  - Star #1 (7-pt zone) at Y=200 — topmost, hardest to reach
  - Star #2 (5-pt zone) at Y=440 — middle
  - Star #3 (3-pt zone) at Y=700 — lowest, easiest to reach
- Serve Line drawn at Y=1100
- Each Star Plate holds up to 4 balls in a 2x2 grid

## Phase 2: Physics & Ball Mechanics — DONE

- Balls are `RigidBody2D` with `CircleShape2D` (radius 18px)
- Incline simulated via constant downward force (`INCLINE_FORCE = 60.0`)
- Default gravity disabled (`gravity_scale = 0`), using `linear_damp = 0.5` for rolling friction
- Ball-to-ball collisions enabled (collision layer 2)
- Custom knockoff system: moving balls manually detect overlap with frozen/snapped balls and trigger displacement via `_handle_knockoff()`
- Balls removed when they roll past Y=1350

## Phase 3: Touch Input & Shot Mechanic — DONE

- Slingshot drag-and-release: drag backward from touch point, release to push
- Visual aim line (Line2D) showing direction and power (color shifts yellow→red)
- Ball spawns at serve position (360, 1150) and receives impulse
- `MAX_POWER = 2000`, `POWER_SCALE = 8.0`
- Mouse input supported for desktop testing (`emulate_touch_from_mouse` enabled)
- After shot, waits for all balls to settle before switching turns

## Phase 4: Star Plate Scoring Detection — DONE

- Star Plates are `Area2D` nodes with `CircleShape2D` (radius 80px)
- `body_entered` signal triggers `_watch_ball()` which awaits settle then snaps
- 4 slots per plate in a 2x2 grid (offset 22px from center)
- Balls snap to nearest open slot when velocity drops below threshold
- Slot occupancy tracked in both `star_plate.gd` (node refs) and `game_manager.gd` (player IDs)
- Knocked-out balls unsnap and get impulse away from the collision

## Phase 5: Scoring System — DONE

- **Base Points:** Star #1: 1pt, Star #2: 2pt, Star #3: 5pt
- **Combo Scoring:** Tracks per-player consecutive placements in same zone
  - 1st ball: base only
  - nth ball (n>=2): base + multiplier*n (Star #1: +n, Star #2: +2n, Star #3: +5n)
  - Streak resets on different zone or missed shot
- **Full Star Bonus:** When all 4 slots are one player's color, bonus = total zone points (effectively doubling)
- Per-zone point tracking in `zone_points_scored` array
- Floating score popups on each placement

## Phase 6: Turn & Match Flow — DONE

- Alternating turns, right-side player (Red) goes first
- Turn switches after all balls settle (up to 15s timeout)
- 12-minute match (two 6-minute halves)
- Halftime: pause with "Continue" button
- Sudden Death overtime: 3 minutes, first to score wins
- Timer managed in `hud.gd` `_process()`

## Phase 7: UI & Game Screens — DONE

- **Title screen:** CanvasLayer (layer 10) with game title, subtitle, Play button
- **HUD:** Top bar with Red score, half indicator, timer, Blue score
- **Turn indicator:** Bottom of screen, colored label
- **Combo label:** Top area, shows "COMBO xN! +pts" for 1.5s
- **Center message:** Large text for halftime, overtime, game over announcements
- **Continue button:** Shown at halftime only

## Phase 8: Visual Polish & Mobile Optimization — TODO

- [ ] Table texture (wood or felt surface) — currently using solid color `_draw()`
- [ ] Ball visual improvements — currently simple colored circles with highlight
- [ ] Star Plate decorations — star shapes, glow effects
- [ ] Sound effects: ball rolling, collision, scoring chime, combo fanfare
- [ ] Touch feedback (haptic)
- [ ] Score breakdown on game over screen
- [ ] "Play Again" button on game over
- [ ] Rules summary screen accessible from title
- [ ] Responsive layout testing on various screen sizes
- [ ] Performance profiling on mobile devices
- [ ] Android/iOS export configuration

---

## Tech Summary

| Aspect | Choice |
|--------|--------|
| Engine | Godot 4.6 (GDScript) |
| Rendering | 2D |
| Orientation | Portrait (720x1280) |
| Multiplayer | Local pass-and-play (same device) |
| Physics | RigidBody2D, custom incline force, linear_damp for friction |
| Input | Touch slingshot (mouse emulated for desktop) |
| Platform | Android + iOS export (not yet configured) |

## Current Physics Tuning

| Parameter | Value | Location |
|-----------|-------|----------|
| INCLINE_FORCE | 60.0 | ball.gd |
| linear_damp | 0.5 | ball.gd |
| MAX_POWER | 2000.0 | shot_controller.gd |
| POWER_SCALE | 8.0 | shot_controller.gd |
| Ball radius | 18.0 | ball.gd |
| Plate radius | 80.0 | star_plate.gd |
| Bounce | 0.3 | ball.gd (PhysicsMaterial) |
| Friction | 0.3 | ball.gd (PhysicsMaterial) |
