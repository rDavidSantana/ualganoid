# UAlganoid

A Breakout / Arkanoid-style game built with Processing, featuring 5 handcrafted levels, power-ups, animated backgrounds, and a full sound system.

## Gameplay

- Control the paddle to keep the ball in play and break all the blocks
- Collect falling power-ups to gain advantages (multi-ball, fire mode)
- Clear all 5 levels to win — each level loaded from an external `.lvl` file
- 3 lives per game, score tracked throughout

## Features

- Animated GIF backgrounds and UI elements
- Full sound system: background music, block break, power-up, level-up, game-over, and victory sounds
- Custom font and themed visuals (beach theme)
- Power-ups: multi-ball expansion and fire mode
- Game states: Main menu, Instructions, Game, Game Over, Victory
- Level files (`level_1.lvl` → `level_5.lvl`) for easy level design

## Tech Stack

- **[Processing 4](https://processing.org/)** — Java-based creative coding environment
- **gifAnimation** library — animated GIF rendering
- **processing.sound** library — audio playback

## How to Run

1. Install [Processing 4](https://processing.org/download)
2. Open the Processing IDE and install the required libraries via **Sketch → Import Library → Manage Libraries**:
   - `gifAnimation`
   - `Sound`
3. Open `UAlganoid.pde` in Processing
4. Press the **Run** button (▶)

## Project Structure

```
Projeto 2/
├── UAlganoid.pde   # Main sketch — game loop, states, setup
├── Ball.pde        # Ball physics and rendering
├── Pad.pde         # Paddle input and movement
├── Block.pde       # Block grid and destruction
├── PowerUp.pde     # Power-up types and behaviour
├── level_1.lvl     # Level layouts (1–5)
└── data/           # Assets: images, GIFs, sounds, font
```
