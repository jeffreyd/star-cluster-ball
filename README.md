# Star Cluster Ball

A mobile implementation of **Star Cluster Ball** (Xing Luo Qiu / 星落球), a fast-paced two-player competitive tabletop game. Built with Godot 4.6.

Two players take turns pushing colored balls up an inclined table, aiming to land them in three **Star Plate** scoring zones. Strategic placement earns combo bonuses, and filling an entire zone with your color doubles your points.

## How to Play

1. **Drag and release** to push a ball up the table (slingshot mechanic — drag backward, release to launch)
2. **Aim for the Star Plates** — three scoring zones on the upper portion of the table
3. Players **alternate turns** after each shot
4. **Knock opponent balls out** of Star Plates to deny them points
5. Highest score after 12 minutes wins

### Scoring

| Zone | Base Points | Combo Bonus (nth consecutive) | Full Star Bonus |
|------|-------------|-------------------------------|-----------------|
| Star #1 (top) | 1 pt | +n | Double zone total |
| Star #2 (mid) | 2 pts | +2n | Double zone total |
| Star #3 (low) | 5 pts | +5n | Double zone total |

- **Combos** build when you place balls in the same zone on consecutive turns (starting from the 2nd ball)
- **Full Star** is achieved when all 4 slots in a zone are your color
- Tied at the end? **Sudden Death** overtime — first to score wins

## Getting Started

### Requirements

- [Godot 4.6](https://godotengine.org/download) or later

### Running the Game

1. Clone this repository:
   ```
   git clone <repo-url>
   cd star-cluster-ball
   ```

2. Open in Godot:
   - Launch Godot
   - Click **Import** and navigate to the project folder
   - Select `project.godot` and click **Import & Edit**

3. Press **F5** (or the Play button) to run the game

### Desktop Controls

The game is designed for mobile touch input, but works on desktop with mouse:
- **Click and drag** to aim (drag away from your target, like a slingshot)
- **Release** to launch the ball

## Project Structure

```
project.godot        # Project configuration
scenes/
  main.tscn          # Main game scene
  ball.tscn          # Ball prefab
  star_plate.tscn    # Star Plate scoring zone prefab
scripts/
  game_manager.gd    # Game state, scoring, match flow (autoload)
  main.gd            # Scene controller
  table.gd           # Table rendering
  ball.gd            # Ball physics
  ball_visual.gd     # Ball rendering
  star_plate.gd      # Scoring zone detection
  shot_controller.gd # Input handling
  hud.gd             # UI overlay
  title_screen.gd    # Title screen
```

## Status

The core game is fully playable with all mechanics implemented:
- Slingshot shot mechanic with aim indicator
- Physics simulation (inclined table, ball collisions, displacement)
- Full scoring system (base points, combos, Full Star bonus)
- Match flow (two halves, halftime, sudden death overtime)
- Turn management and timer

Visual polish (textures, sound effects, animations) and mobile export configuration are planned but not yet implemented.

## License

This project is not affiliated with any official Star Cluster Ball organization. The rules are based on community consensus and adapted for digital play.
