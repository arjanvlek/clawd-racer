@:bitmap("images/clawd_icon.png")
class ClawdIconData extends flash.display.BitmapData {}

class RaceScreen {
    private var sprite:flash.display.Sprite;
    private var gameLayer:flash.display.Sprite;
    private var hudLayer:flash.display.Sprite;
    private var clawdSprite:flash.display.Sprite;

    private var track:Track;
    private var trackDef:TrackDef;
    private var player:PlayerCar;
    private var aiCars:Array<AICar>;
    private var allCars:Array<Car>;
    private var camera:Camera;
    private var checkpoint:Checkpoint;
    private var hud:HUD;
    private var sound:SoundManager;
    private var pauseOverlay:PauseOverlay;
    private var powerUps:Array<PowerUp>;
    private var rockets:Array<Rocket>;
    private var explosions:Array<{x:Float, y:Float, timer:Float}>;

    private var raceTime:Float;
    private var countdownTime:Float;
    private var state:String; // "countdown", "racing", "finished", "paused"
    private var prevState:String;
    private var lastTick:Int;
    private var trackIndex:Int;

    public var raceFinished:Bool;
    public var quitToMenu:Bool;
    private var enginePreloaded:Bool;
    public var results:Array<{name:String, time:Float, bestLap:Float, color:Int}>;
    private var finishOrder:Int;

    private static inline var TOTAL_LAPS:Int = 3;

    public function new(parent:flash.display.Sprite, trackIndex:Int, sharedSound:SoundManager) {
        this.trackIndex = trackIndex;
        sprite = new flash.display.Sprite();
        parent.addChild(sprite);

        gameLayer = new flash.display.Sprite();
        sprite.addChild(gameLayer);

        // Clawd icon on player car roof (rotated 90° left, scaled to fit)
        clawdSprite = new flash.display.Sprite();
        var iconData = new ClawdIconData(14, 11);
        var iconBmp = new flash.display.Bitmap(iconData);
        iconBmp.smoothing = true;
        iconBmp.rotation = -90;
        // After -90° rotation: bitmap's origin shifts. Scale to fit car (10x8)
        var scale = 8.0 / 14.0; // fit the 14px dimension into 8px
        iconBmp.scaleX = scale;
        iconBmp.scaleY = scale;
        // Center on car: after -90° rotation, bitmap draws rightward and upward
        iconBmp.x = -Std.int(11 * scale / 2); // half of original width scaled
        iconBmp.y = Std.int(14 * scale / 2);  // half of original height scaled
        clawdSprite.addChild(iconBmp);
        sprite.addChild(clawdSprite);

        hudLayer = new flash.display.Sprite();
        sprite.addChild(hudLayer);

        raceFinished = false;
        quitToMenu = false;
        results = [];
        finishOrder = 0;

        trackDef = TrackData.get(trackIndex);
        track = new Track(trackDef);
        track.preRender();

        camera = new Camera(800, 600, trackDef.worldW, trackDef.worldH);
        checkpoint = new Checkpoint(trackDef.waypoints, trackDef.checkpoints, trackDef.halfWidth, TOTAL_LAPS);

        // Create player at start position
        var startAngle = track.getStartAngle();
        var wp0 = trackDef.waypoints[0];

        // Perpendicular offset for grid positions
        var nx = -Math.sin(startAngle);
        var ny = Math.cos(startAngle);
        var backDx = -Math.cos(startAngle);
        var backDy = -Math.sin(startAngle);

        player = new PlayerCar(wp0.x + nx * 15 + backDx * 30, wp0.y + ny * 15 + backDy * 30, startAngle);

        // AI cars with different difficulties
        aiCars = [];
        var aiDefs = [
            {color: 0xCC0000, name: "Red", mult: 1.02, offsetX: -1, offsetBack: 0},
            {color: 0x3333CC, name: "Blue", mult: 0.97, offsetX: 1, offsetBack: 1},
            {color: 0xCCCC00, name: "Yellow", mult: 0.93, offsetX: -1, offsetBack: 2}
        ];
        for (def in aiDefs) {
            var ax = wp0.x + nx * 15 * def.offsetX + backDx * (30 + def.offsetBack * 35);
            var ay = wp0.y + ny * 15 * def.offsetX + backDy * (30 + def.offsetBack * 35);
            var ai = new AICar(ax, ay, startAngle, def.color, def.name, def.mult, trackDef.waypoints);
            aiCars.push(ai);
        }

        // Collect all cars
        allCars = [player.car];
        for (ai in aiCars) allCars.push(ai.car);

        // Power-ups
        powerUps = PowerUp.spawnSet(trackDef.waypoints, trackDef.halfWidth, 4);
        rockets = [];
        explosions = [];

        hud = new HUD(hudLayer);
        hud.drawBackground();

        sound = sharedSound;
        sound.preloadRaceMusic(trackIndex);

        state = "countdown";
        prevState = "";
        enginePreloaded = false;
        countdownTime = 3.0;
        raceTime = 0;
        lastTick = flash.Lib.getTimer();

        // Center camera on player immediately
        camera.x = player.car.x - 400;
        camera.y = player.car.y - 300;
    }

    public function onKeyDown(code:Int):Void {
        if (code == 27) { // ESC
            if (state == "racing" || state == "countdown") {
                prevState = state;
                state = "paused";
                pauseOverlay = new PauseOverlay(sprite);
                sound.stopEngine();
            } else if (state == "paused") {
                resume();
            }
            return;
        }
        if (state == "paused" && code == 81) { // Q = quit
            quitToMenu = true;
            sound.stopEngine();
            return;
        }
        player.onKeyDown(code);
    }

    public function onKeyUp(code:Int):Void {
        player.onKeyUp(code);
    }

    private function resume():Void {
        state = prevState;
        if (pauseOverlay != null) {
            pauseOverlay.destroy();
            pauseOverlay = null;
        }
        lastTick = flash.Lib.getTimer();
        if (state == "racing") sound.startEngine();
    }

    public function tick():Void {
        if (state == "paused") return;

        var now = flash.Lib.getTimer();
        var dt = (now - lastTick) / 1000.0;
        lastTick = now;

        // Cap dt to prevent spiral of death
        if (dt > 0.1) dt = 0.1;
        if (dt <= 0) return;

        if (state == "countdown") {
            updateCountdown(dt);
            renderFrame();
            return;
        }

        if (state == "racing") {
            raceTime += dt;
            updateRacing(dt);
            renderFrame();
            updateHUD();
        }
    }

    private function updateCountdown(dt:Float):Void {
        countdownTime -= dt;

        // Preload one engine sound per frame during countdown (avoids FP9 audio deadlock)
        if (!enginePreloaded) {
            enginePreloaded = sound.preloadEngineStep();
        }

        if (countdownTime > 2) {
            hud.showCountdown("3");
            if (countdownTime + dt > 3 && countdownTime <= 3) sound.playBeep();
        } else if (countdownTime > 1) {
            hud.showCountdown("2");
            if (countdownTime + dt > 2 && countdownTime <= 2) sound.playBeep();
        } else if (countdownTime > 0) {
            hud.showCountdown("1");
            if (countdownTime + dt > 1 && countdownTime <= 1) sound.playBeep();
        } else {
            hud.showCountdown("GO!");
            if (countdownTime + dt > 0) {
                sound.playBeepGo();
                sound.startEngine();    // unmutes — already playing silently
                sound.startRaceMusic(); // unmutes preloaded music (or starts fresh if preload failed)
            }
            sound.tick(dt); // enable self-healing retry during countdown→racing gap
            if (countdownTime < -1) {
                hud.hideCountdown();
                state = "racing";
                raceTime = 0;
                for (c in allCars) c.currentLapStart = 0;
            }
        }
    }

    private function updateRacing(dt:Float):Void {
        // Update sound cooldowns
        sound.tick(dt);

        // Tick power-up respawn timers
        for (pu in powerUps) {
            pu.tick(dt, trackDef.waypoints, trackDef.halfWidth);
        }

        // Update player
        var playerOnTrack = track.isOnTrack(player.car.x, player.car.y);
        player.update(playerOnTrack, dt);

        // Update AI
        for (ai in aiCars) {
            var aiOnTrack = track.isOnTrack(ai.car.x, ai.car.y);
            ai.update(allCars, aiOnTrack, dt);
        }

        // Power-up pickup detection
        for (pu in powerUps) {
            if (!pu.active) continue;
            for (c in allCars) {
                if (c.finished) continue;
                if (pu.checkPickup(c)) {
                    var puType = pu.type;
                    c.applyPowerup(puType);
                    pu.active = false;
                    pu.respawnTimer = 8.0;
                    if (c.isPlayer) {
                        sound.playPickup();
                        if (puType == "speed") sound.playBoost();
                    }
                    break;
                }
            }
        }

        // Rocket creation
        if (player.firedRocket) {
            rockets.push(new Rocket(player.car.x, player.car.y, player.car.angle, player.car));
            sound.playRocketFire();
        }
        for (ai in aiCars) {
            if (ai.firedRocket) {
                rockets.push(new Rocket(ai.car.x, ai.car.y, ai.car.angle, ai.car));
                sound.playRocketFire();
            }
        }

        // Rocket updates and hit detection
        var ri = rockets.length;
        while (ri > 0) {
            ri--;
            var r = rockets[ri];
            r.update(dt);
            if (!r.alive) {
                rockets.splice(ri, 1);
                continue;
            }
            var hit = false;
            for (c in allCars) {
                if (c.finished || c.stunTimer > 0) continue;
                if (r.checkHit(c)) {
                    c.stunTimer = 3.0;
                    c.speed *= 0.3;
                    r.alive = false;
                    explosions.push({x: c.x, y: c.y, timer: 0.5});
                    sound.playExplosion();
                    rockets.splice(ri, 1);
                    hit = true;
                    break;
                }
            }
        }

        // Explosion timer tick
        var ei = explosions.length;
        while (ei > 0) {
            ei--;
            explosions[ei].timer -= dt;
            if (explosions[ei].timer <= 0) {
                explosions.splice(ei, 1);
            }
        }

        // Car-car collisions
        var collisionOccurred = false;
        for (i in 0...allCars.length) {
            for (j in (i + 1)...allCars.length) {
                var d = MathUtil.dist(allCars[i].x, allCars[i].y, allCars[j].x, allCars[j].y);
                if (d < 22) {
                    allCars[i].collideWith(allCars[j]);
                    if (allCars[i].isPlayer || allCars[j].isPlayer) collisionOccurred = true;
                }
            }
        }
        if (collisionOccurred) sound.playCollision();

        // Track boundary push-back
        for (c in allCars) {
            if (track.pushInsideBounds(c) && c.isPlayer) {
                sound.playCollision();
            }
        }

        // Checkpoint detection
        for (c in allCars) {
            if (c.finished) continue;
            var result = checkpoint.check(c.prevX, c.prevY, c.x, c.y, c.lap, c.nextCheckpoint);
            c.lap = result.lap;
            c.nextCheckpoint = result.nextCp;
            if (result.crossedStart && c.lap > 1) {
                // Completed a lap — record time
                var lapTime = raceTime - c.currentLapStart;
                if (lapTime < c.bestLapTime) c.bestLapTime = lapTime;
                c.currentLapStart = raceTime;
            }
            if (result.finished) {
                c.finished = true;
                finishOrder++;
                c.position = finishOrder;
                c.finishTime = raceTime;
            }
        }

        // Update positions for non-finished cars
        updatePositions();

        // Engine sound: speed ratio + throttle state
        var throttle:Float = 0;
        if (player.isKey(87) || player.isKey(38)) throttle = 1.0; // W or Up
        sound.updateEngine(Math.abs(player.car.speed) / 350.0, throttle);

        // Handbrake screech
        if (player.isKey(17) && Math.abs(player.car.speed) > 100) {
            sound.playScreech();
        }

        // Camera follow
        camera.follow(player.car.x, player.car.y, dt);

        // Check if all cars finished
        var allDone = true;
        for (c in allCars) {
            if (!c.finished) { allDone = false; break; }
        }
        if (player.car.finished) {
            // Wait a moment then show results
            if (raceTime - player.car.finishTime > 2.0 || allDone) {
                finishRace();
            }
        }
    }

    private function updatePositions():Void {
        // Sort by progress for position display
        var sorted = allCars.copy();
        sorted.sort(function(a:Car, b:Car):Int {
            if (a.finished && !b.finished) return -1;
            if (!a.finished && b.finished) return 1;
            if (a.finished && b.finished) return a.position - b.position;
            var pa = checkpoint.getProgress(a.lap, a.nextCheckpoint, a.x, a.y);
            var pb = checkpoint.getProgress(b.lap, b.nextCheckpoint, b.x, b.y);
            return pb > pa ? 1 : (pb < pa ? -1 : 0);
        });
        for (i in 0...sorted.length) {
            if (!sorted[i].finished) {
                sorted[i].position = i + 1;
            }
        }
    }

    private function finishRace():Void {
        sound.stopEngine();
        sound.stopRaceMusic();
        state = "finished";
        raceFinished = true;

        // Assign positions to any unfinished cars
        for (c in allCars) {
            if (!c.finished) {
                finishOrder++;
                c.position = finishOrder;
                c.finishTime = raceTime;
                c.finished = true;
            }
        }

        // Sort by position
        var sorted = allCars.copy();
        sorted.sort(function(a:Car, b:Car):Int {
            return a.position - b.position;
        });

        results = [];
        for (c in sorted) {
            results.push({name: c.name, time: c.finishTime, bestLap: c.bestLapTime, color: c.color});
        }
    }

    private function renderFrame():Void {
        var g = gameLayer.graphics;
        g.clear();

        // Draw track
        track.render(g, camera.x, camera.y, 800, 600);

        // Power-ups (on road surface, under cars)
        for (pu in powerUps) {
            pu.draw(g, camera.x, camera.y, raceTime);
        }

        // Draw cars (AI first, player on top)
        for (ai in aiCars) {
            ai.car.draw(g, camera.x, camera.y);
        }
        player.car.draw(g, camera.x, camera.y);

        // Rockets (on top of cars for visibility)
        for (r in rockets) {
            r.draw(g, camera.x, camera.y);
        }

        // Explosions
        for (e in explosions) {
            var esx = e.x - camera.x;
            var esy = e.y - camera.y;
            var progress = 1.0 - (e.timer / 0.5);
            var radius = 10 + progress * 20;
            var alpha = 1.0 - progress;
            g.beginFill(0xFF6600, alpha * 0.8);
            g.drawCircle(esx, esy, radius);
            g.endFill();
            g.beginFill(0xFFCC00, alpha * 0.5);
            g.drawCircle(esx, esy, radius * 0.6);
            g.endFill();
        }

        // Position clawd icon on player car roof
        clawdSprite.x = player.car.x - camera.x;
        clawdSprite.y = player.car.y - camera.y;
        clawdSprite.rotation = player.car.angle * 180 / Math.PI;
    }

    private function updateHUD():Void {
        var lapClamp = player.car.lap > TOTAL_LAPS ? TOTAL_LAPS : player.car.lap;
        var currentLapTime = raceTime - player.car.currentLapStart;
        hud.update(lapClamp, TOTAL_LAPS, raceTime, player.car.position, allCars.length,
                   player.car.speed, currentLapTime, player.car.bestLapTime);
        // Power-up HUD
        var effect = "";
        var effectTime:Float = 0;
        if (player.car.stunTimer > 0) { effect = "stun"; effectTime = player.car.stunTimer; }
        else if (player.car.speedBoostTimer > 0) { effect = "speed"; effectTime = player.car.speedBoostTimer; }
        else if (player.car.snailTimer > 0) { effect = "snail"; effectTime = player.car.snailTimer; }
        hud.updatePowerupDisplay(player.car.rockets, effect, effectTime);
        hud.drawBackground();
    }

    public function destroy():Void {
        sound.stopEngine();
        sound.stopRaceMusic();
        if (pauseOverlay != null) pauseOverlay.destroy();
        if (sprite.parent != null) {
            sprite.parent.removeChild(sprite);
        }
    }
}
