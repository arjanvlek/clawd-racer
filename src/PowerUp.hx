class PowerUp {
    public var x:Float;
    public var y:Float;
    public var type:String; // "speed", "rocket", "snail"
    public var active:Bool;
    public var respawnTimer:Float;

    private static inline var PICKUP_RADIUS:Float = 20.0;
    private static inline var RESPAWN_DELAY:Float = 8.0;
    private static inline var VISUAL_RADIUS:Float = 10.0;
    private static inline var BOB_SPEED:Float = 3.0;
    private static inline var BOB_AMOUNT:Float = 2.0;

    public function new(x:Float, y:Float, type:String) {
        this.x = x;
        this.y = y;
        this.type = type;
        this.active = true;
        this.respawnTimer = 0;
    }

    public static function spawnSet(waypoints:Array<{x:Float, y:Float}>, halfWidth:Float, count:Int):Array<PowerUp> {
        var items:Array<PowerUp> = [];
        var types = ["speed", "rocket", "snail"];
        var seed = flash.Lib.getTimer();
        for (i in 0...count) {
            var pos = randomRoadPos(waypoints, halfWidth, seed);
            seed = pos.seed;
            seed = lcg(seed);
            var typeIdx = seed % types.length;
            if (typeIdx < 0) typeIdx = -typeIdx;
            items.push(new PowerUp(pos.x, pos.y, types[typeIdx]));
        }
        return items;
    }

    private static function lcg(seed:Int):Int {
        // Same LCG as Track.hx scenery
        return (seed * 1103515245 + 12345) & 0x7FFFFFFF;
    }

    private static function randomRoadPos(waypoints:Array<{x:Float, y:Float}>, halfWidth:Float, seed:Int):{x:Float, y:Float, seed:Int} {
        var n = waypoints.length;
        seed = lcg(seed);
        var segIdx = seed % n;
        if (segIdx < 0) segIdx = -segIdx;
        var next = (segIdx + 1) % n;

        seed = lcg(seed);
        var t = (seed & 0xFFFF) / 65536.0;

        var px = waypoints[segIdx].x + (waypoints[next].x - waypoints[segIdx].x) * t;
        var py = waypoints[segIdx].y + (waypoints[next].y - waypoints[segIdx].y) * t;

        // Perpendicular offset
        var dx = waypoints[next].x - waypoints[segIdx].x;
        var dy = waypoints[next].y - waypoints[segIdx].y;
        var len = Math.sqrt(dx * dx + dy * dy);
        if (len > 0) {
            var nx = -dy / len;
            var ny = dx / len;
            seed = lcg(seed);
            var offset = ((seed & 0xFFFF) / 65536.0 - 0.5) * halfWidth * 0.6;
            px += nx * offset;
            py += ny * offset;
        }

        return {x: px, y: py, seed: seed};
    }

    public function tick(dt:Float, waypoints:Array<{x:Float, y:Float}>, halfWidth:Float):Void {
        if (active) return;
        respawnTimer -= dt;
        if (respawnTimer <= 0) {
            var types = ["speed", "rocket", "snail"];
            var seed = flash.Lib.getTimer();
            var pos = randomRoadPos(waypoints, halfWidth, seed);
            x = pos.x;
            y = pos.y;
            seed = lcg(pos.seed);
            var typeIdx = seed % types.length;
            if (typeIdx < 0) typeIdx = -typeIdx;
            type = types[typeIdx];
            active = true;
        }
    }

    public function checkPickup(car:Car):Bool {
        if (!active) return false;
        return MathUtil.dist(car.x, car.y, x, y) < PICKUP_RADIUS;
    }

    public function draw(g:flash.display.Graphics, camX:Float, camY:Float, time:Float):Void {
        if (!active) return;
        var sx = x - camX;
        var sy = y - camY + Math.sin(time * BOB_SPEED) * BOB_AMOUNT;

        // Off-screen culling
        if (sx < -20 || sx > 820 || sy < -20 || sy > 620) return;

        // Outer circle
        var color:Int;
        if (type == "speed") color = 0x33FF33;
        else if (type == "rocket") color = 0xFF3300;
        else color = 0xFF3333; // snail

        g.beginFill(color, 0.85);
        g.drawCircle(sx, sy, VISUAL_RADIUS);
        g.endFill();

        // Inner icon
        g.beginFill(0xFFFFFF);
        if (type == "speed") {
            // Lightning bolt
            g.moveTo(sx - 2, sy - 6);
            g.lineTo(sx + 2, sy - 1);
            g.lineTo(sx - 1, sy - 1);
            g.lineTo(sx + 2, sy + 6);
            g.lineTo(sx - 2, sy + 1);
            g.lineTo(sx + 1, sy + 1);
            g.lineTo(sx - 2, sy - 6);
        } else if (type == "rocket") {
            // Triangle (missile)
            g.moveTo(sx, sy - 6);
            g.lineTo(sx + 4, sy + 4);
            g.lineTo(sx - 4, sy + 4);
            g.lineTo(sx, sy - 6);
        } else {
            // Small circle (snail shell)
            g.drawCircle(sx, sy, 4);
        }
        g.endFill();
    }
}
