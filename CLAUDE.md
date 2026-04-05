# Clawd Racer

A mid-2000s style top-down 2D racing game compiled to SWF (Flash Player 9), hosted on an IE6-compatible website.

## Toolchain

- **Language**: Haxe 4.3.7 (`brew install haxe`)
- **Target**: SWF (Flash Player 9) via `--swf` flag
- **Build config**: `build.hxml` — sets main class, SWF output, version 9, 800×600 canvas at 30 FPS
- **Build script**: `build.sh` — generates sound effects with ffmpeg, then compiles with Haxe
- **Runtime**: Requires [Ruffle](https://ruffle.rs/) browser extension (or actual Flash Player) to play in modern browsers
- **Environment variable**: `export HAXE_STD_PATH="/opt/homebrew/lib/haxe/std"` required before `haxe` commands

### Why Haxe

Haxe compiles directly to SWF bytecode (AVM2). It's OCaml-based, runs natively on current macOS — no Java dependency. The alternative (Apache Flex SDK's `mxmlc`) requires Java 6-8 which conflicts with OpenJDK 25 on the system.

### Build command

```bash
export HAXE_STD_PATH="/opt/homebrew/lib/haxe/std"
haxe build.hxml
```

Or use `./build.sh` which also regenerates sound effects.

## Architecture

### State Machine (Main.hx)

The game uses a simple state machine with fade transitions between screens:

```
Menu → (fade to black) → Racing → (fade to black) → Results
  ↑                                                      |
  └──────────────── (fade to black) ─────────────────────┘
```

`Main.hx` owns a `SoundManager` for menu/race music and a full-screen black `Shape` overlay for fade transitions. The fade overlay always stays on top via `ensureOverlayOnTop()`. Input is blocked during transitions (`fadeState != ""`).

### Screen Classes

| Class | Purpose |
|-------|---------|
| `MenuScreen` | Track selection with 3-stage fade-in animation (background → logo → panel) |
| `RaceScreen` | Game loop: countdown → racing → finish detection |
| `ResultsScreen` | Standings table with times, "Race Again" / "Main Menu" buttons |
| `PauseOverlay` | Semi-transparent overlay, ESC to resume, Q to quit |

### Game Loop (RaceScreen.hx)

The race screen uses `ENTER_FRAME` (30 FPS) with delta-time capping at 0.1s:

1. **Countdown phase**: 3-2-1-GO with beep sounds, engine starts at GO, race music starts at GO
2. **Racing phase** per frame:
   - `sound.tick(dt)` — update cooldown timers
   - `player.update()` — read keyboard input, apply physics
   - `ai.update()` — waypoint following + collision avoidance
   - Car-car collision detection and resolution
   - Track boundary push-back
   - Checkpoint crossing detection (line-segment intersection)
   - Position ranking (by checkpoint progress)
   - Engine sound update (speed ratio + throttle state)
   - Camera smooth-follow
   - Render: track bitmap → AI cars → player car → clawd icon → HUD

### Car Physics (Car.hx)

All cars share the same physics model via `applyPhysics(throttle, steerInput, handbrake, onTrack, dt)`:

| Parameter | Value |
|-----------|-------|
| Acceleration | 300 px/s² |
| Brake deceleration | 400 px/s² |
| Max speed | 350 px/s (modified by `speedMult`) |
| Reverse max | 105 px/s |
| Friction (on track) | 2.0 drag coefficient |
| Friction (off track) | 8.0 drag coefficient |
| Steering rate | 3.0 rad/s at full speed, proportional to speed |
| Handbrake | 1.5× steering, 5.0 drag |

**Collision resolution**: Cars pushed apart with extra 2px margin to prevent re-overlap. Both cars lose 60% speed on impact. Sound has 0.5s cooldown to prevent spam.

### AI Behavior (AICar.hx)

AI cars follow track waypoints with proportional steering (`angleDiff * 2.5`). Key behaviors:

- **Turn anticipation**: Looks 2 waypoints ahead, eases throttle to 70% for sharp turns (>0.8 rad), 50% for very sharp (>1.2 rad)
- **Car avoidance**: Steers away from cars within 60px ahead
- **Stuck detection**: If no position change for 2s, nudges forward with offset steering
- **Handbrake**: Only for extreme turns (>1.2 rad sharpness within 60px)

**Difficulty via speed multiplier**:
- Red: 1.02 (2% faster than player — hard)
- Blue: 0.97
- Yellow: 0.93

**AI rocket behavior**: Fires at nearest car ahead within 300px and ~45° cone. 2-second cooldown after pickup prevents instant-fire. AI does not actively seek power-ups — pickups happen naturally while following waypoints.

### Power-Up System

**PowerUp.hx**: 4 power-ups spawn on the track at random road positions (random segment + perpendicular offset within halfWidth). Types: `"speed"` (cyan), `"rocket"` (red), `"snail"` (purple). On pickup: deactivate, respawn at new position after 8s with re-randomized type.

| Type | Effect | Duration | Visual |
|------|--------|----------|--------|
| Speed Boost | 1.5× max speed | 3s | Cyan ring around car |
| Rocket | Fire projectile (space key) | Until fired | Red triangle in bottom-left HUD |
| Snail | 0.5× max speed | 3s | Purple ring around car |

**Car.hx power-up state**: `hasRocket`, `speedBoostTimer`, `snailTimer`, `stunTimer`. Speed boost and snail cancel each other. Stun (from rocket hit) causes rapid deceleration and disables all input for 3s (yellow ring). `tickEffects(dt)` decrements timers. Effect multiplier applied in `applyPhysics()` speed limits: `maxSpd = MAX_SPEED * speedMult * effectMult`.

**Rocket.hx**: Projectile travels at 600 px/s in firing car's facing direction. Max lifetime 2s. Hit radius 18px (skips owner car). On hit: target stunned for 3s, loses 70% speed, explosion visual (expanding orange/yellow circles, 0.5s) + explosion sound.

**Controls**: Spacebar fires a rocket (keypress consumed via `keysDown.set(32, false)` to prevent repeat-fire). Ctrl (keyCode 17) is the handbrake.

**Rendering order**: Track → Power-ups → AI cars → Player car → Rockets → Explosions → Clawd icon → HUD.

### Track System

**TrackDef** (typedef): waypoints, halfWidth, worldW/H, checkpoints, theme name.

**TrackData.hx**: 4 track definitions with waypoints rotated so the start/finish line is on a straight section (not a corner).

| Track | Waypoints | Half-width | World size | Theme |
|-------|-----------|------------|------------|-------|
| City Circuit | 20 | 35 | 2000×1500 | Buildings with lit windows |
| Desert Dash | 16 | 40 | 2800×1900 | Cacti |
| Jungle Run | 30 | 27 | 1500×1500 | Trees with canopy |
| Country Road | 18 | 32 | 2500×2000 | Fences and haystacks |

**Important constraint**: World dimensions must stay ≤2880px in each axis — Flash Player 9's BitmapData limit. The Desert track was originally 3000×2000 which caused a silent failure (empty screen).

**Track.hx** pre-renders the entire track (road, scenery, start line) to a single `BitmapData` at race start. Only cars + HUD are redrawn per frame. Scenery uses sprites from Kenney's Top-Down Tanks Redux pack (CC0), embedded via `@:bitmap` in `SceneryAssets.hx`. A seeded PRNG ensures consistent placement, checking distance to road segments to avoid placing objects on the track. Sprites are stamped onto the pre-rendered bitmap via `BitmapData.copyPixels()` with alpha merging. Each theme has a curated list of 10 sprite assets (e.g. city gets barrels/crates/fences, jungle gets green trees/leaves/barricades).

### Checkpoint System (Checkpoint.hx)

Uses line-segment intersection to detect when a car crosses a checkpoint line (perpendicular to the track at each checkpoint waypoint). Cars must cross checkpoints in order — skipping ahead doesn't count. When all checkpoints are crossed, the lap counter increments.

Progress for position ranking: `(lap - 1) * numCheckpoints + nextCheckpoint + fractionalDistance`.

### Camera (Camera.hx)

Smooth-follow with lerp factor `5 * dt`, clamped to world bounds.

### HUD (HUD.hx)

Displays: lap counter, race time, position, current lap time, best lap time, speed (km/h). Countdown text uses a 72pt font with height=100px TextField (originally was 30px which caused clipping). Dark background drawn behind countdown text for readability.

## Audio System (SoundManager.hx)

### Engine Audio — 4-Layer System

Based on the architecture from [markeasting/engine-audio](https://github.com/markeasting/engine-audio) (MIT license). Uses the BAC Mono vehicle configuration.

**4 audio layers**, all playing simultaneously as loops:
- `engine_on_low.mp3` — from `BAC_Mono_onlow.wav` (throttle engaged, low RPM)
- `engine_on_high.mp3` — from `BAC_Mono_onhigh.wav` (throttle engaged, high RPM)
- `engine_off_low.mp3` — from `BAC_Mono_offlow.wav` (throttle released, low RPM)
- `engine_off_high.mp3` — from `BAC_Mono_offveryhigh.wav` (throttle released, high RPM)

**Equal-power cosine crossfade** (exact formula from original repo):
```
crossFade(value, start, end):
  x = clamp((value - start) / (end - start), 0, 1)
  gain1 = cos((1 - x) * 0.5 * π)   // high layer
  gain2 = cos(x * 0.5 * π)          // low layer
```

**Two crossfade axes**:
- **RPM blend**: Speed mapped to 1000-9000 RPM. Crossfade between low↔high samples across RPM 3000-6500.
- **Throttle blend**: Crossfade between on↔off samples based on W/Up key state.

**Final gain** = `throttle_blend × rpm_blend × base_volume (0.4)`

Note: Flash does not support pitch/playback-rate modification on `SoundChannel`, so the original repo's detune feature (`detune = (currentRPM - sampleRPM) * 0.2` cents) cannot be replicated. The crossfade-only approach still produces convincing results.

### Sound Effects

Generated with ffmpeg:
- `beep.mp3` — 880Hz sine, 0.2s (countdown)
- `beep_go.mp3` — 1320Hz sine, 0.3s (go signal)
- `collision.mp3` — pink noise burst, 0.3s (0.5s cooldown)
- `screech.mp3` — filtered white noise, 0.5s (0.4s cooldown)
- `explosion.mp3` — low-freq pink noise, 0.4s (rocket hit, 0.5s cooldown)
- `pickup.mp3` — ascending 3-tone chime 660→880→1100Hz, 0.24s (power-up pickup)
- `boost.mp3` — rising whoosh, 0.3s (speed boost activation)

### Music

- `menu_music.mp3` — "Indie Kart Main Menu Theme" (first 15s trimmed, 48kbps mono, loops at 50% volume). Plays on menu and results screens.
- `race_city.mp3` — "Midnight Gridlock" (Suno, 48kbps mono 22050 Hz, loops at 60% volume). City Circuit.
- `race_desert.mp3` — "Desert Dash" (Suno, 48kbps mono 22050 Hz, loops at 60% volume). Desert Dash.
- `race_jungle.mp3` — "Jungle Run" (Suno, 48kbps mono 22050 Hz, loops at 60% volume). Jungle Run.
- `race_country.mp3` — "Country Road" (Suno, 48kbps mono 22050 Hz, loops at 60% volume). Country Road.

All race music starts at GO and stops when the race finishes or the player quits.

### Audio Conversion

All music and engine samples are converted with ffmpeg before embedding:

```bash
# Race music: convert to mono 48kbps MP3 at 22050 Hz (Flash-native sample rate), strip cover art
ffmpeg -y -i input.mp3 -ac 1 -ar 22050 -b:a 48k -vn sounds/output.mp3

# Menu music: trim first 15 seconds, mono 48kbps
ffmpeg -y -ss 15 -i input.mp3 -ac 1 -b:a 48k sounds/menu_music.mp3

# Engine samples: extract 2s loop from middle of WAV source
ffmpeg -y -i input.wav -ss 2 -t 2 -ac 1 -b:a 48k sounds/output.mp3

# Logo: remove black background, scale, preserve alpha
ffmpeg -y -i input.png -vf "scale=320:-1,colorkey=black:0.15:0.15" -pix_fmt rgba images/logo.png
```

### Embedding

All audio is embedded into the SWF using Haxe's `@:sound("path")` metadata on classes extending `flash.media.Sound`. Similarly, images use `@:bitmap("path")` on classes extending `flash.display.BitmapData`.

## Menu Animation (MenuScreen.hx)

3-stage fade-in using `ENTER_FRAME`:
1. **0–1.0s**: Background image fades in
2. **0.8–1.8s**: Logo fades in (top-right, with `smoothing = true`)
3. **1.5–2.5s**: Panel with track selection fades in

The menu uses 3 separate sprite layers (bgLayer, logoLayer, panelLayer) because `sprite.graphics` renders below child display objects — drawing the panel on the main sprite's graphics would be hidden behind the background bitmap child.

Input is blocked until the panel reaches 50% alpha. The animation listener removes itself when complete.

## Player Car Icon

The Clawd character icon (`images/clawd_icon.png`, 14×11px with alpha) is displayed on the player car's roof. It's embedded via `@:bitmap`, placed in a `Sprite` with -90° rotation and scaled to fit the car body. The sprite is positioned at the player car's screen coordinates each frame and rotates with `car.angle`.

## Website (index.html + style.css)

- HTML 4.01 Transitional, table-based layout
- IE6-compatible: CSS1/basic CSS2, no floats, conditional comments for Flash `<object>` embedding
- Dark theme (#1a1a2e) with neon green (#00ff00) and orange (#ff6600) accents
- Period-accurate touches: `<marquee>`, visitor counter (random JS), "Best viewed in IE 6.0"
- Nested `<object>`/`<embed>` with IE conditional comments
- Ruffle fallback instructions for modern browsers

## File Structure

```
├── build.hxml              # Haxe build config
├── build.sh                # Sound generation + compile script
├── index.html              # IE6-compatible website
├── style.css               # IE6-compatible CSS
├── clawd-racer.swf         # Compiled output (~2.3MB)
├── sounds/                 # Audio assets (embedded into SWF)
│   ├── engine_on_low.mp3   # BAC Mono throttle-on low RPM
│   ├── engine_on_high.mp3  # BAC Mono throttle-on high RPM
│   ├── engine_off_low.mp3  # BAC Mono throttle-off low RPM
│   ├── engine_off_high.mp3 # BAC Mono throttle-off high RPM
│   ├── collision.mp3       # Generated pink noise
│   ├── screech.mp3         # Generated filtered white noise
│   ├── explosion.mp3       # Generated low-freq pink noise (rocket hit)
│   ├── pickup.mp3          # Generated ascending 3-tone chime (power-up pickup)
│   ├── boost.mp3           # Generated rising whoosh (speed boost)
│   ├── beep.mp3            # Generated 880Hz sine
│   ├── beep_go.mp3         # Generated 1320Hz sine
│   ├── menu_music.mp3      # "Indie Kart Main Menu Theme"
│   └── race_city.mp3       # "Midnight Gridlock"
├── images/
│   ├── menu_bg.jpg         # Menu background (800×600)
│   ├── logo.png            # Game logo with transparency (320×213)
│   ├── clawd_icon.png      # Player car roof icon (14×11)
│   ├── get_flash.gif       # Flash Player download button placeholder
│   └── scenery/            # Kenney Top-Down Tanks Redux sprites (CC0)
│       ├── tree_green_large.png   # 36×36 top-down tree canopy (green)
│       ├── tree_green_small.png   # 24×24 top-down tree canopy (green)
│       ├── tree_brown_large.png   # 36×36 top-down tree canopy (brown/autumn)
│       ├── tree_brown_small.png   # 24×24 top-down tree canopy (brown/autumn)
│       ├── tree_twigs.png         # 20×16 fallen twigs/branches
│       ├── leaf.png               # 8×10 single leaf
│       ├── barrel_red.png         # 16×16 top-down barrel (red)
│       ├── barrel_green.png       # 16×16 top-down barrel (green)
│       ├── barrel_rust.png        # 16×16 top-down barrel (rusty)
│       ├── barrel_black.png       # 16×16 top-down barrel (black)
│       ├── crate_wood.png         # 20×20 top-down wooden crate
│       ├── crate_metal.png        # 20×20 top-down metal crate
│       ├── fence_red.png          # 40×13 red road fence/barrier
│       ├── fence_yellow.png       # 40×12 yellow road fence/barrier
│       ├── barricade_wood.png     # 22×22 wooden X-barricade
│       ├── barricade_metal.png    # 22×22 metal X-barricade
│       ├── sandbag_brown.png      # 24×16 brown sandbag
│       ├── sandbag_beige.png      # 24×16 beige sandbag
│       ├── oil_spill_large.png    # 28×28 large oil puddle
│       └── oil_spill_small.png    # 14×14 small oil puddle
└── src/                    # Haxe source files
    ├── Main.hx             # Entry point, state machine, fade transitions
    ├── MenuScreen.hx       # Track selection with 3-stage animation
    ├── RaceScreen.hx       # Game loop, countdown, race logic
    ├── ResultsScreen.hx    # Race results display
    ├── PauseOverlay.hx     # Pause screen
    ├── Car.hx              # Physics, collision, rendering
    ├── PlayerCar.hx        # Keyboard input → Car physics
    ├── AICar.hx            # Waypoint following AI
    ├── Track.hx            # Road rendering, pre-render to bitmap, collision
    ├── TrackData.hx        # 4 track definitions (waypoint arrays)
    ├── TrackDef.hx         # TrackDef typedef
    ├── HUD.hx              # Lap/time/position display
    ├── Camera.hx           # Smooth-follow viewport
    ├── Checkpoint.hx       # Lap/checkpoint crossing detection
    ├── SoundManager.hx     # 4-layer engine audio, music, SFX
    ├── PowerUp.hx          # Power-up spawning, pickup, respawn, rendering
    ├── Rocket.hx           # Rocket projectile physics, hit detection, rendering
    ├── SceneryAssets.hx    # Embedded scenery sprites (Kenney CC0) + theme lists
    └── MathUtil.hx         # lerp, angleDiff, clamp, distToSegment, etc.
```

## External Sources

| Source | Used for | License |
|--------|----------|---------|
| [Kenney's Top-Down Tanks Redux](https://kenney.nl/assets/topdown-tanks-redux) | Track scenery sprites (trees, barrels, crates, fences, barricades, sandbags, oil spills) | CC0 1.0 Universal |
| [markeasting/engine-audio](https://github.com/markeasting/engine-audio) | BAC Mono engine WAV samples + crossfade algorithm | MIT |
| User-provided "Indie Kart Main Menu Theme" MP3 (Suno) | Menu/results background music | Non-commercial |
| User-provided "Midnight Gridlock" MP3 (Suno) | City Circuit race music | Non-commercial |
| [Menu background image](https://chatgpt.com/share/69bd08c9-54fc-800f-ae1c-be186634b1b3) (ChatGPT) | Menu screen background | — |
| User-provided "Desert Dash" MP3 (Suno) | Desert Dash race music | Non-commercial |
| User-provided "Jungle Run" MP3 (Suno) | Jungle Run race music | Non-commercial |
| User-provided "Country Road" MP3 (Suno) | Country Road race music | Non-commercial |
| [Logo image](https://chatgpt.com/share/69bd08c9-54fc-800f-ae1c-be186634b1b3) (ChatGPT) | Menu screen title logo | — |
| [Finish flag icon](https://www.flaticon.com/free-icon/finish-flag_1247820) (Flaticon) | Finish flag icon | Flaticon license |
| [Clawd logo](https://www.stickermule.com/claudecode/item/19156131) (Anthropic) | Player car roof icon | — |

## Known Limitations & Findings

- **No pitch shifting in Flash**: `SoundChannel` has no `detune` or `playbackRate` property. The engine audio relies solely on crossfading between pre-recorded samples at different RPMs, unlike the original engine-audio repo which also pitch-shifts based on RPM difference.
- **BitmapData size limit**: Flash Player 9 limits BitmapData to 2880×2880 pixels. Track world dimensions must stay within this. Exceeding it causes silent failure (empty/black screen).
- **Haxe sub-types**: Typedefs defined alongside a class in the same `.hx` file are module sub-types and need full qualification (`Module.TypeName`) from other files. Easier to put typedefs in their own files (hence `TrackDef.hx` is separate from `TrackData.hx`).
- **Display list vs graphics**: `sprite.graphics` renders below all child display objects. To layer graphics (like a panel) above a child bitmap, use separate Sprite layers.
- **Sound cooldowns**: Without cooldowns, collision/screech sounds fire every frame during overlap, causing audio spam. 0.5s / 0.4s cooldowns resolve this.
- **`@:sound` / `@:bitmap` metadata**: Haxe's Flash target embeds assets directly into the SWF. Classes must extend `flash.media.Sound` or `flash.display.BitmapData`. Multiple such classes can coexist in one `.hx` file as module sub-types.
- **SWF version**: Targeting `--swf-version 9` (Flash Player 9, 2006). All APIs used are available in FP9. The deprecated `--swf-header` flag was replaced with `-D swf-header=800:600:30:1a1a2e`.
- **Ruffle compatibility**: The game runs well in Ruffle. Looping sounds (`play(0, 999999, transform)`) and `SoundTransform` mutations on channels work correctly.
- **MP3 sample rates for Flash Player**: Race music must use 22050 Hz (a native Flash Player sample rate), not 48000 Hz. Real Flash Player 10 on Windows XP fails to play 48 kHz MP3s when decoded concurrently with other sounds — the non-standard sample rate increases decode load and the SWF DefineSound tag cannot represent 48 kHz (only 5512/11025/22050/44100). Ruffle handles 48 kHz fine, masking the issue. Menu music at 48 kHz works because it plays alone (no concurrent decodes).
