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

    private function drawScenery(g:flash.display.Graphics):Void {
        // Seed-based pseudo-random for consistent scenery
        var seed = waypoints.length * 7 + Std.int(halfWidth);
        for (i in 0...40) {
            seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
            var sx = (seed % Std.int(worldW - 100)) + 50;
            seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
            var sy = (seed % Std.int(worldH - 100)) + 50;

            // Check if too close to road
            var tooClose = false;
            for (j in 0...waypoints.length) {
                var next = (j + 1) % waypoints.length;
                var d = MathUtil.distToSegment(sx, sy, waypoints[j].x, waypoints[j].y, waypoints[next].x, waypoints[next].y);
                if (d < halfWidth + 30) {
                    tooClose = true;
                    break;
                }
            }
            if (tooClose) continue;

            switch (theme) {
                case "city":
                    // Buildings
                    seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
                    var bw = 20 + seed % 40;
                    seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
                    var bh = 20 + seed % 40;
                    seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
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

                case "desert":
                    // Cacti
                    g.beginFill(0x2d5a1e);
                    g.drawRect(sx - 2, sy - 15, 4, 20);
                    g.drawRect(sx + 2, sy - 10, 8, 3);
                    g.drawRect(sx + 7, sy - 14, 3, 7);
                    g.drawRect(sx - 8, sy - 8, 6, 3);
                    g.drawRect(sx - 8, sy - 12, 3, 7);
                    g.endFill();

                case "jungle":
                    // Trees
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

                case "country":
                    // Fences and haystacks
                    if (i % 3 == 0) {
                        // Haystack
                        g.beginFill(0xBB9933);
                        g.drawCircle(sx, sy, 6);
                        g.endFill();
                        g.beginFill(0xAA8822);
                        g.drawRect(sx - 6, sy, 12, 4);
                        g.endFill();
                    } else {
                        // Fence segment
                        g.lineStyle(2, 0x8B6914);
                        g.moveTo(sx - 12, sy);
                        g.lineTo(sx + 12, sy);
                        g.moveTo(sx - 8, sy - 6);
                        g.lineTo(sx - 8, sy + 2);
                        g.moveTo(sx + 8, sy - 6);
                        g.lineTo(sx + 8, sy + 2);
                        g.lineStyle();
                    }

                default:
            }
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
        // Check against each road segment boundary
        var closestDist:Float = 999999;
        var closestSegIdx = 0;

        for (i in 0...waypoints.length) {
            var next = (i + 1) % waypoints.length;
            var d = MathUtil.distToSegment(car.x, car.y, waypoints[i].x, waypoints[i].y, waypoints[next].x, waypoints[next].y);
            if (d < closestDist) {
                closestDist = d;
                closestSegIdx = i;
            }
        }

        // If outside world bounds, push back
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
