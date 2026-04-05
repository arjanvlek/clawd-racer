class Track {
    public var waypoints:Array<{x:Float, y:Float}>;
    public var halfWidth:Float;
    public var worldW:Float;
    public var worldH:Float;
    public var theme:String;
    public var name:String;

    private var preRendered:flash.display.BitmapData;

    public function new(def:TrackDef) {
        this.waypoints = def.waypoints;
        this.halfWidth = def.halfWidth;
        this.worldW = def.worldW;
        this.worldH = def.worldH;
        this.theme = def.theme;
        this.name = def.name;
    }

    public function preRender():Void {
        preRendered = new flash.display.BitmapData(Std.int(worldW), Std.int(worldH), false, getBgColor());
        var shape = new flash.display.Shape();
        var g = shape.graphics;

        // Draw grass/background pattern
        drawBackground(g);

        // Draw road
        drawRoad(g);

        // Draw start/finish line
        drawStartLine(g);

        var mat = new flash.geom.Matrix();
        preRendered.draw(shape, mat);

        // Draw scenery sprites directly onto the pre-rendered bitmap
        drawScenerySprites();
    }

    private function getBgColor():Int {
        return switch (theme) {
            case "city": 0x2a2a3a;
            case "desert": 0xc2a645;
            case "jungle": 0x1a5c1a;
            case "country": 0x4a8c3a;
            default: 0x3a6a3a;
        };
    }

    private function drawBackground(g:flash.display.Graphics):Void {
        g.beginFill(getBgColor());
        g.drawRect(0, 0, worldW, worldH);
        g.endFill();

        var seed = Std.int(worldW) * 13 + Std.int(worldH) * 7;
        switch (theme) {
            case "city":
                // Faint grid suggesting city blocks
                g.lineStyle(1, 0x222233, 0.1);
                var x:Float = 80;
                while (x < worldW) {
                    g.moveTo(x, 0);
                    g.lineTo(x, worldH);
                    x += 80;
                }
                var y:Float = 80;
                while (y < worldH) {
                    g.moveTo(0, y);
                    g.lineTo(worldW, y);
                    y += 80;
                }
                g.lineStyle();

            case "desert":
                // Scattered sand texture dots
                for (i in 0...25) {
                    seed = nextSeed(seed);
                    var dx = seed % Std.int(worldW);
                    seed = nextSeed(seed);
                    var dy = seed % Std.int(worldH);
                    seed = nextSeed(seed);
                    var dr = 1 + seed % 3;
                    g.beginFill(0xd4b84a, 0.25);
                    g.drawCircle(dx, dy, dr);
                    g.endFill();
                }

            case "jungle":
                // Dark undergrowth blobs
                for (i in 0...12) {
                    seed = nextSeed(seed);
                    var jx = seed % Std.int(worldW);
                    seed = nextSeed(seed);
                    var jy = seed % Std.int(worldH);
                    seed = nextSeed(seed);
                    var jr = 20 + seed % 25;
                    g.beginFill(0x0a4a0a, 0.15);
                    g.drawCircle(jx, jy, jr);
                    g.endFill();
                }

            case "country":
                // Lighter field patches
                for (i in 0...10) {
                    seed = nextSeed(seed);
                    var cx = seed % Std.int(worldW);
                    seed = nextSeed(seed);
                    var cy = seed % Std.int(worldH);
                    seed = nextSeed(seed);
                    var cr = 30 + seed % 25;
                    g.beginFill(0x5aaa4a, 0.1);
                    g.drawCircle(cx, cy, cr);
                    g.endFill();
                }

            default:
        }
    }

    private function drawRoad(g:flash.display.Graphics):Void {
        // Road outline (darker edge)
        g.lineStyle(Std.int(halfWidth * 2 + 8), 0x333333);
        g.moveTo(waypoints[0].x, waypoints[0].y);
        for (i in 1...waypoints.length) {
            g.lineTo(waypoints[i].x, waypoints[i].y);
        }
        g.lineTo(waypoints[0].x, waypoints[0].y);

        // Road surface
        var roadColor = switch (theme) {
            case "city": 0x555555;
            case "desert": 0x8a7a50;
            case "jungle": 0x6a5a40;
            case "country": 0x666666;
            default: 0x666666;
        };
        g.lineStyle(Std.int(halfWidth * 2), roadColor);
        g.moveTo(waypoints[0].x, waypoints[0].y);
        for (i in 1...waypoints.length) {
            g.lineTo(waypoints[i].x, waypoints[i].y);
        }
        g.lineTo(waypoints[0].x, waypoints[0].y);

        // Center line (dashed effect - draw dots)
        g.lineStyle(1, 0xCCCC00, 0.5);
        for (i in 0...waypoints.length) {
            var next = (i + 1) % waypoints.length;
            var ax = waypoints[i].x;
            var ay = waypoints[i].y;
            var bx = waypoints[next].x;
            var by = waypoints[next].y;
            var segLen = MathUtil.dist(ax, ay, bx, by);
            var steps = Std.int(segLen / 20);
            for (s in 0...steps) {
                if (s % 2 == 0) {
                    var t1 = s / steps;
                    var t2 = (s + 1) / steps;
                    g.moveTo(MathUtil.lerp(ax, bx, t1), MathUtil.lerp(ay, by, t1));
                    g.lineTo(MathUtil.lerp(ax, bx, t2), MathUtil.lerp(ay, by, t2));
                }
            }
        }
    }

    private static inline function nextSeed(s:Int):Int {
        return (s * 1103515245 + 12345) & 0x7FFFFFFF;
    }

    private function drawScenerySprites():Void {
        var assets = SceneryAssets.getForTheme(theme);
        var numAssets = assets.length;
        if (numAssets == 0) return;

        // Seed-based pseudo-random for consistent scenery
        var seed = waypoints.length * 7 + Std.int(halfWidth);
        for (i in 0...100) {
            seed = nextSeed(seed);
            var sx = (seed % Std.int(worldW - 100)) + 50;
            seed = nextSeed(seed);
            var sy = (seed % Std.int(worldH - 100)) + 50;

            // Check if too close to road
            var tooClose = false;
            for (j in 0...waypoints.length) {
                var next = (j + 1) % waypoints.length;
                var d = MathUtil.distToSegment(sx, sy, waypoints[j].x, waypoints[j].y, waypoints[next].x, waypoints[next].y);
                if (d < halfWidth + 35) {
                    tooClose = true;
                    break;
                }
            }
            if (tooClose) continue;

            // Pick a sprite from the theme's asset list
            seed = nextSeed(seed);
            var asset = assets[seed % numAssets];
            var aw = asset.width;
            var ah = asset.height;

            // Stamp the sprite centered at (sx, sy)
            var destPoint = new flash.geom.Point(sx - Std.int(aw / 2), sy - Std.int(ah / 2));
            var srcRect = new flash.geom.Rectangle(0, 0, aw, ah);
            preRendered.copyPixels(asset, srcRect, destPoint, null, null, true);
        }
    }

    private function drawStartLine(g:flash.display.Graphics):Void {
        var wp0 = waypoints[0];
        var wp1 = waypoints[1];
        var dx = wp1.x - wp0.x;
        var dy = wp1.y - wp0.y;
        var len = Math.sqrt(dx * dx + dy * dy);
        if (len == 0) return;
        var nx = -dy / len;
        var ny = dx / len;

        // Checkerboard start line
        var lineLen = halfWidth * 2;
        var squares = 8;
        var sqSize = lineLen / squares;
        for (s in 0...squares) {
            var t = (s - squares / 2) / squares * 2;
            var bx = wp0.x + nx * t * lineLen / 2;
            var by = wp0.y + ny * t * lineLen / 2;
            g.beginFill(s % 2 == 0 ? 0xFFFFFF : 0x000000);
            g.drawRect(bx - sqSize / 2, by - sqSize / 2, sqSize, sqSize);
            g.endFill();
        }
    }

    public function render(g:flash.display.Graphics, camX:Float, camY:Float, viewW:Float, viewH:Float):Void {
        if (preRendered != null) {
            var mat = new flash.geom.Matrix();
            mat.translate(-camX, -camY);
            g.beginBitmapFill(preRendered, mat, false, false);
            g.drawRect(0, 0, viewW, viewH);
            g.endFill();
        }
    }

    public function isOnTrack(px:Float, py:Float):Bool {
        for (i in 0...waypoints.length) {
            var next = (i + 1) % waypoints.length;
            var d = MathUtil.distToSegment(px, py, waypoints[i].x, waypoints[i].y, waypoints[next].x, waypoints[next].y);
            if (d < halfWidth) return true;
        }
        return false;
    }

    public function pushInsideBounds(car:Car):Bool {
        var pushed = false;
        var margin:Float = 15;
        if (car.x < margin) { car.x = margin; car.speed *= 0.5; pushed = true; }
        if (car.y < margin) { car.y = margin; car.speed *= 0.5; pushed = true; }
        if (car.x > worldW - margin) { car.x = worldW - margin; car.speed *= 0.5; pushed = true; }
        if (car.y > worldH - margin) { car.y = worldH - margin; car.speed *= 0.5; pushed = true; }

        return pushed;
    }

    public function getStartPositions(count:Int):{x:Float, y:Float, angle:Float} {
        // Returns positions staggered behind the start line
        var wp0 = waypoints[0];
        var wpPrev = waypoints[waypoints.length - 1];
        var angle = Math.atan2(wp0.y - wpPrev.y, wp0.x - wpPrev.x);
        return {x: wp0.x, y: wp0.y, angle: angle};
    }

    public function getStartAngle():Float {
        var wp0 = waypoints[0];
        var wp1 = waypoints[1];
        return Math.atan2(wp1.y - wp0.y, wp1.x - wp0.x);
    }
}
