# 🏎️ Clawd Racer

A retro top-down racing game inspired by the mid-2000s Flash era. Race against 3 AI opponents across 4 unique tracks, drift through corners, and try to beat your best lap times!

**Play now at [clawd-racer.com](https://clawd-racer.com)**

![Clawd Racer](images/logo.png)

## How to Play

The game runs in your browser. Since it's built as a Flash SWF file, you'll need the [Ruffle](https://ruffle.rs/) browser extension installed to play in modern browsers.

### Controls

| Key | Action |
|-----|--------|
| **W** / **↑** | Accelerate |
| **S** / **↓** | Brake / Reverse |
| **A** / **←** | Steer Left |
| **D** / **→** | Steer Right |
| **Ctrl** | Handbrake (drift!) |
| **Space** | Fire rocket (when carrying one) |
| **ESC** | Pause |
| **Q** | Quit race (when paused) |
| **1–4** | Quick track select from menu |

### Tips

- Use the **handbrake** (Ctrl) on tight corners to drift through them — it gives you extra turning at the cost of speed
- Pick up **power-ups** on the track — speed boosts, rockets, and snails that slow opponents
- Fire a **rocket** with Space to stun the car ahead of you for 3 seconds
- Going **off-track** slows you down significantly — stay on the road!
- Watch out for **Red** — he's the fastest AI opponent
- Each race is **3 laps** — pace yourself and aim for consistency

## Tracks

### 1. City Circuit
Grid streets with tight 90° corners. A technical track that rewards precise braking and cornering.

### 2. Desert Dash
Long straights and sweeping curves. Build up speed on the straights, but don't overshoot the curves.

### 3. Jungle Run
Narrow and winding with many turns. The tightest track — stay focused and keep it smooth.

### 4. Country Road
Gentle rolling countryside curves. The most forgiving track, great for beginners.

## Power-Ups

Collect items scattered across the track to gain an advantage:

| Power-Up | Color | Effect |
|----------|-------|--------|
| **Speed Boost** | Green | 1.5× max speed for 3 seconds |
| **Rocket** | Red | Fire a projectile with Space — stuns the target for 3 seconds |
| **Snail** | Purple | Slows the nearest opponent to 0.5× speed for 3 seconds |

Power-ups respawn at a new random location 8 seconds after being picked up. AI opponents also pick up and use power-ups!

## Features

- **4 unique tracks** with themed scenery (buildings, cacti, trees, fences)
- **3 AI opponents** with different skill levels
- **Power-ups** — speed boosts, rockets, and snails scattered across the track
- **Rocket combat** — fire projectiles to stun opponents
- **Lap timing** with best lap tracking
- **Engine sounds** that respond to your throttle and speed (based on real BAC Mono engine samples)
- **Unique music** for each track
- **Drift mechanic** with handbrake
- **Countdown sequence** (3-2-1-GO!)
- **Results screen** with positions and times
- **Pause/resume** functionality

## Looking for an old version of Adobe Flash Player?

See https://www.oldversion.com/windows/macromedia-flash-player/macromedia-flash-player-10-1-ie/
for a working version of Adobe Flash Player on Windows XP with IE.

## Credits

- Track scenery sprites from [Kenney's Top-Down Tanks Redux](https://kenney.nl/assets/topdown-tanks-redux) (CC0 1.0 Universal — public domain)
- Engine audio samples from [markeasting/engine-audio](https://github.com/markeasting/engine-audio) (MIT license)
- Race music generated with [Suno](https://suno.com) (non-commercial use)
- Finish flag icon from [Flaticon](https://www.flaticon.com/free-icon/finish-flag_1247820)
- Clawd character from [Anthropic](https://www.stickermule.com/claudecode/item/19156131)
- Logo generated with ChatGPT ([View conversation](https://chatgpt.com/share/69bd08c9-54fc-800f-ae1c-be186634b1b3))

---

## Development

### Requirements

- [Haxe](https://haxe.org/) 4.3+ (`brew install haxe` on macOS)
- [ffmpeg](https://ffmpeg.org/) (for generating sound effects)

### Building

```bash
export HAXE_STD_PATH="/opt/homebrew/lib/haxe/std"

# Full build (regenerate sounds + compile)
./build.sh

# Compile only
haxe build.hxml
```

This produces `clawd-racer.swf` (targeting Flash Player 9).

### Testing

Open `index.html` in a browser with the [Ruffle](https://ruffle.rs/) extension installed.

### Distribution

The following files and directories are needed for the game to be playable as a browser game:

- `images/` (entire directory)
- `clawd-racer.swf`
- `index.html`
- `style.css`

Upload these to any web hosting provider, or transfer them (as ZIP file) to an old computer and play 
directly by double-clicking `index.html`. 

### Architecture

See [CLAUDE.md](CLAUDE.md) for detailed technical documentation covering the game architecture, physics, AI system, audio engine, and known limitations.
