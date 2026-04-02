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

        // Draw scenery
        drawScenery(g);

        // Draw start/finish line
        drawStartLine(g);

        var mat = new flash.geom.Matrix();
        preRendered.draw(shape, mat);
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

    private function drawScenery(g:flash.display.Graphics):Void {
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

            // Pick object type via weighted random
            seed = nextSeed(seed);
            var roll = seed % 100;

            switch (theme) {
                case "city":
                    if (roll < 40) seed = drawBuilding(g, sx, sy, seed);
                    else if (roll < 60) seed = drawStreetLight(g, sx, sy, seed);
                    else if (roll < 75) seed = drawParkedCar(g, sx, sy, seed);
                    else if (roll < 90) seed = drawDumpster(g, sx, sy, seed);
                    else drawFireHydrant(g, sx, sy);

                case "desert":
                    if (roll < 35) drawCactus(g, sx, sy);
                    else if (roll < 60) seed = drawRock(g, sx, sy, seed);
                    else if (roll < 75) seed = drawDeadTree(g, sx, sy, seed);
                    else if (roll < 90) seed = drawTumbleweed(g, sx, sy, seed);
                    else drawSkull(g, sx, sy);

                case "jungle":
                    if (roll < 35) drawJungleTree(g, sx, sy);
                    else if (roll < 55) seed = drawPalmTree(g, sx, sy, seed);
                    else if (roll < 75) seed = drawBush(g, sx, sy, seed);
                    else if (roll < 90) seed = drawRuinBlock(g, sx, sy, seed);
                    else seed = drawVine(g, sx, sy, seed);

                case "country":
                    if (roll < 20) drawHaystack(g, sx, sy);
                    else if (roll < 35) drawFenceSegment(g, sx, sy);
                    else if (roll < 55) seed = drawBarn(g, sx, sy, seed);
                    else if (roll < 70) drawWindmill(g, sx, sy);
                    else if (roll < 85) drawCow(g, sx, sy);
                    else seed = drawPond(g, sx, sy, seed);

                default:
            }
        }
    }

    // ---- City scenery ----

    private function drawBuilding(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var bw = 20 + seed % 40;
        seed = nextSeed(seed);
        var bh = 20 + seed % 40;
        seed = nextSeed(seed);
        var shade = 0x40 + seed % 0x30;
        g.beginFill((shade << 16) | (shade << 8) | shade);
        g.drawRect(sx - bw / 2, sy - bh / 2, bw, bh);
        g.endFill();
        // Windows
        g.beginFill(0xFFFF88, 0.6);
        var wx = sx - bw / 2 + 4;
        while (wx < sx + bw / 2 - 4) {
            var wy = sy - bh / 2 + 4;
            while (wy < sy + bh / 2 - 4) {
                g.drawRect(wx, wy, 3, 3);
                wy += 7;
            }
            wx += 7;
        }
        g.endFill();
        return seed;
    }

    private function drawStreetLight(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var height = 14 + seed % 6;
        // Pole
        g.beginFill(0x888888);
        g.drawRect(sx - 1, sy - height, 2, height);
        g.endFill();
        // Lamp glow
        g.beginFill(0xFFFF66, 0.2);
        g.drawCircle(sx, sy - height, 6);
        g.endFill();
        // Lamp
        g.beginFill(0xFFFF88);
        g.drawCircle(sx, sy - height, 3);
        g.endFill();
        return seed;
    }

    private function drawParkedCar(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var colors = [0xCC2222, 0x2244AA, 0xDDDDDD, 0x333333, 0x22AA44];
        var col = colors[seed % colors.length];
        // Body
        g.beginFill(col);
        g.drawRect(sx - 5, sy - 3, 10, 6);
        g.endFill();
        // Wheels
        g.beginFill(0x222222);
        g.drawCircle(sx - 3, sy + 3, 1.5);
        g.drawCircle(sx + 3, sy + 3, 1.5);
        g.endFill();
        return seed;
    }

    private function drawDumpster(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        // Body
        g.beginFill(0x2a5a2a);
        g.drawRect(sx - 5, sy - 4, 10, 8);
        g.endFill();
        // Lid
        g.beginFill(0x3a7a3a);
        g.drawRect(sx - 5, sy - 5, 10, 2);
        g.endFill();
        return seed;
    }

    private function drawFireHydrant(g:flash.display.Graphics, sx:Float, sy:Float):Void {
        g.beginFill(0xCC2222);
        g.drawRect(sx - 2, sy - 3, 4, 6);
        g.drawCircle(sx, sy - 3, 2.5);
        g.endFill();
    }

    // ---- Desert scenery ----

    private function drawCactus(g:flash.display.Graphics, sx:Float, sy:Float):Void {
        g.beginFill(0x2d5a1e);
        g.drawRect(sx - 2, sy - 15, 4, 20);
        g.drawRect(sx + 2, sy - 10, 8, 3);
        g.drawRect(sx + 7, sy - 14, 3, 7);
        g.drawRect(sx - 8, sy - 8, 6, 3);
        g.drawRect(sx - 8, sy - 12, 3, 7);
        g.endFill();
    }

    private function drawRock(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var r = 5 + seed % 8;
        g.beginFill(0x8a7a6a);
        g.moveTo(sx - r, sy + r * 0.3);
        g.lineTo(sx - r * 0.5, sy - r * 0.6);
        g.lineTo(sx + r * 0.3, sy - r * 0.7);
        g.lineTo(sx + r, sy + r * 0.2);
        g.lineTo(sx + r * 0.4, sy + r * 0.5);
        g.lineTo(sx - r, sy + r * 0.3);
        g.endFill();
        // Highlight
        g.beginFill(0x9a8a7a, 0.4);
        g.moveTo(sx - r * 0.3, sy - r * 0.4);
        g.lineTo(sx + r * 0.2, sy - r * 0.5);
        g.lineTo(sx + r * 0.5, sy);
        g.lineTo(sx - r * 0.3, sy - r * 0.4);
        g.endFill();
        return seed;
    }

    private function drawDeadTree(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var h = 10 + seed % 8;
        // Trunk
        g.beginFill(0x5a4030);
        g.drawRect(sx - 1.5, sy - h, 3, h);
        g.endFill();
        // Branches
        g.lineStyle(1, 0x5a4030);
        g.moveTo(sx, sy - h * 0.7);
        g.lineTo(sx + 6, sy - h - 2);
        g.moveTo(sx, sy - h * 0.5);
        g.lineTo(sx - 5, sy - h + 1);
        g.lineStyle();
        return seed;
    }

    private function drawTumbleweed(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var r = 4 + seed % 4;
        g.beginFill(0x8a7040, 0.6);
        g.drawCircle(sx, sy, r);
        g.endFill();
        // Cross lines
        g.lineStyle(1, 0x6a5030, 0.5);
        g.moveTo(sx - r * 0.7, sy - r * 0.7);
        g.lineTo(sx + r * 0.7, sy + r * 0.7);
        g.moveTo(sx + r * 0.7, sy - r * 0.7);
        g.lineTo(sx - r * 0.7, sy + r * 0.7);
        g.lineStyle();
        return seed;
    }

    private function drawSkull(g:flash.display.Graphics, sx:Float, sy:Float):Void {
        // Head
        g.beginFill(0xDDCCBB);
        g.drawEllipse(sx - 3, sy - 2.5, 6, 5);
        g.endFill();
        // Eyes
        g.beginFill(0x333333);
        g.drawCircle(sx - 1, sy - 0.5, 0.8);
        g.drawCircle(sx + 1, sy - 0.5, 0.8);
        g.endFill();
    }

    // ---- Jungle scenery ----

    private function drawJungleTree(g:flash.display.Graphics, sx:Float, sy:Float):Void {
        g.beginFill(0x4a3020);
        g.drawRect(sx - 2, sy - 5, 4, 10);
        g.endFill();
        g.beginFill(0x0a7a0a);
        g.drawCircle(sx, sy - 10, 10);
        g.endFill();
        g.beginFill(0x0a6a0a, 0.7);
        g.drawCircle(sx - 5, sy - 6, 7);
        g.drawCircle(sx + 5, sy - 6, 7);
        g.endFill();
    }

    private function drawPalmTree(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var h = 16 + seed % 6;
        // Trunk
        g.beginFill(0x6a4a2a);
        g.drawRect(sx - 1.5, sy - h, 3, h);
        g.endFill();
        // Fronds (4 curved leaves)
        g.lineStyle(2, 0x1a8a1a);
        g.moveTo(sx, sy - h);
        g.curveTo(sx + 10, sy - h - 4, sx + 14, sy - h + 6);
        g.moveTo(sx, sy - h);
        g.curveTo(sx - 10, sy - h - 4, sx - 14, sy - h + 6);
        g.moveTo(sx, sy - h);
        g.curveTo(sx + 6, sy - h - 8, sx + 4, sy - h + 8);
        g.moveTo(sx, sy - h);
        g.curveTo(sx - 6, sy - h - 8, sx - 4, sy - h + 8);
        g.lineStyle();
        // Coconuts
        g.beginFill(0x5a3a1a);
        g.drawCircle(sx + 1, sy - h + 1, 1.5);
        g.drawCircle(sx - 1, sy - h + 2, 1.5);
        g.endFill();
        return seed;
    }

    private function drawBush(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var r1 = 4 + seed % 4;
        seed = nextSeed(seed);
        var r2 = 3 + seed % 4;
        g.beginFill(0x0a6a1a);
        g.drawCircle(sx - 2, sy, r1);
        g.endFill();
        g.beginFill(0x0a8a2a, 0.8);
        g.drawCircle(sx + 3, sy - 1, r2);
        g.endFill();
        g.beginFill(0x088a18, 0.7);
        g.drawCircle(sx, sy - 3, r2 - 1);
        g.endFill();
        return seed;
    }

    private function drawRuinBlock(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var bw = 8 + seed % 7;
        seed = nextSeed(seed);
        var bh = 6 + seed % 5;
        // Stone
        g.beginFill(0x7a7a6a);
        g.drawRect(sx - bw / 2, sy - bh / 2, bw, bh);
        g.endFill();
        // Moss
        g.beginFill(0x2a6a2a, 0.4);
        g.drawRect(sx - bw / 2, sy - bh / 2, bw, bh * 0.4);
        g.endFill();
        // Crack line
        g.lineStyle(1, 0x5a5a4a, 0.5);
        g.moveTo(sx - bw * 0.3, sy - bh * 0.3);
        g.lineTo(sx + bw * 0.2, sy + bh * 0.2);
        g.lineStyle();
        return seed;
    }

    private function drawVine(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var h = 10 + seed % 8;
        // Stem
        g.lineStyle(2, 0x1a6a1a);
        g.moveTo(sx, sy);
        g.lineTo(sx, sy + h);
        g.lineStyle();
        // Leaves
        g.beginFill(0x2a8a2a);
        g.drawCircle(sx - 2, sy + h * 0.3, 2);
        g.drawCircle(sx + 2, sy + h * 0.6, 2);
        g.drawCircle(sx - 1, sy + h * 0.8, 1.5);
        g.endFill();
        return seed;
    }

    // ---- Country scenery ----

    private function drawHaystack(g:flash.display.Graphics, sx:Float, sy:Float):Void {
        g.beginFill(0xBB9933);
        g.drawCircle(sx, sy, 6);
        g.endFill();
        g.beginFill(0xAA8822);
        g.drawRect(sx - 6, sy, 12, 4);
        g.endFill();
    }

    private function drawFenceSegment(g:flash.display.Graphics, sx:Float, sy:Float):Void {
        g.lineStyle(2, 0x8B6914);
        g.moveTo(sx - 12, sy);
        g.lineTo(sx + 12, sy);
        g.moveTo(sx - 8, sy - 6);
        g.lineTo(sx - 8, sy + 2);
        g.moveTo(sx + 8, sy - 6);
        g.lineTo(sx + 8, sy + 2);
        g.lineStyle();
    }

    private function drawBarn(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var bw = 16 + seed % 6;
        var bh = 12 + seed % 4;
        // Walls
        g.beginFill(0xAA2222);
        g.drawRect(sx - bw / 2, sy - bh / 2, bw, bh);
        g.endFill();
        // Roof (triangle)
        g.beginFill(0x5a3a1a);
        g.moveTo(sx - bw / 2 - 2, sy - bh / 2);
        g.lineTo(sx, sy - bh / 2 - 8);
        g.lineTo(sx + bw / 2 + 2, sy - bh / 2);
        g.lineTo(sx - bw / 2 - 2, sy - bh / 2);
        g.endFill();
        // Door
        g.beginFill(0xEEEEDD);
        g.drawRect(sx - 2, sy + bh / 2 - 6, 4, 6);
        g.endFill();
        return seed;
    }

    private function drawWindmill(g:flash.display.Graphics, sx:Float, sy:Float):Void {
        // Tower
        g.beginFill(0x999999);
        g.drawRect(sx - 2, sy - 18, 4, 18);
        g.endFill();
        // Blades
        g.lineStyle(1, 0x777777);
        g.moveTo(sx, sy - 18);
        g.lineTo(sx, sy - 26);
        g.moveTo(sx, sy - 18);
        g.lineTo(sx + 8, sy - 18);
        g.moveTo(sx, sy - 18);
        g.lineTo(sx, sy - 10);
        g.moveTo(sx, sy - 18);
        g.lineTo(sx - 8, sy - 18);
        g.lineStyle();
        // Hub
        g.beginFill(0x666666);
        g.drawCircle(sx, sy - 18, 1.5);
        g.endFill();
    }

    private function drawCow(g:flash.display.Graphics, sx:Float, sy:Float):Void {
        // Body
        g.beginFill(0xEEEEEE);
        g.drawEllipse(sx - 4, sy - 2.5, 8, 5);
        g.endFill();
        // Spots
        g.beginFill(0x333333);
        g.drawCircle(sx - 1, sy - 1, 1.5);
        g.drawCircle(sx + 2, sy + 0.5, 1);
        g.endFill();
        // Head
        g.beginFill(0xBB9977);
        g.drawCircle(sx + 5, sy - 1, 2.5);
        g.endFill();
        // Legs
        g.beginFill(0x222222);
        g.drawRect(sx - 3, sy + 2.5, 1, 3);
        g.drawRect(sx + 2, sy + 2.5, 1, 3);
        g.endFill();
    }

    private function drawPond(g:flash.display.Graphics, sx:Float, sy:Float, seed:Int):Int {
        seed = nextSeed(seed);
        var pw = 12 + seed % 7;
        seed = nextSeed(seed);
        var ph = 8 + seed % 5;
        // Water
        g.beginFill(0x3366AA, 0.7);
        g.drawEllipse(sx - pw / 2, sy - ph / 2, pw, ph);
        g.endFill();
        // Reeds
        g.lineStyle(1, 0x4a8a3a);
        g.moveTo(sx - pw / 2 + 2, sy);
        g.lineTo(sx - pw / 2 + 2, sy - 5);
        g.moveTo(sx + pw / 2 - 2, sy - 1);
        g.lineTo(sx + pw / 2 - 2, sy - 6);
        g.lineStyle();
        return seed;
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
