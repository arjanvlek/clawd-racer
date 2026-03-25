class Rocket {
    public var x:Float;
    public var y:Float;
    public var angle:Float;
    public var alive:Bool;
    public var ownerCar:Car;
    private var lifetime:Float;

    private static inline var SPEED:Float = 600.0;
    private static inline var MAX_LIFETIME:Float = 2.0;
    private static inline var HIT_RADIUS:Float = 18.0;
    private static inline var VISUAL_LENGTH:Float = 8.0;
    private static inline var VISUAL_WIDTH:Float = 3.0;

    public function new(x:Float, y:Float, angle:Float, owner:Car) {
        this.x = x;
        this.y = y;
        this.angle = angle;
        this.ownerCar = owner;
        this.alive = true;
        this.lifetime = 0;
    }

    public function update(dt:Float):Void {
        if (!alive) return;
        x += Math.cos(angle) * SPEED * dt;
        y += Math.sin(angle) * SPEED * dt;
        lifetime += dt;
        if (lifetime > MAX_LIFETIME) {
            alive = false;
        }
    }

    public function checkHit(car:Car):Bool {
        if (!alive) return false;
        if (car == ownerCar) return false;
        return MathUtil.dist(x, y, car.x, car.y) < HIT_RADIUS;
    }

    public function draw(g:flash.display.Graphics, camX:Float, camY:Float):Void {
        if (!alive) return;
        var sx = x - camX;
        var sy = y - camY;
        if (sx < -20 || sx > 820 || sy < -20 || sy > 620) return;

        var cos = Math.cos(angle);
        var sin = Math.sin(angle);

        // Rocket body (oriented triangle)
        g.beginFill(0xFF3300);
        g.moveTo(sx + cos * VISUAL_LENGTH, sy + sin * VISUAL_LENGTH);
        g.lineTo(sx - cos * 4 - sin * VISUAL_WIDTH, sy - sin * 4 + cos * VISUAL_WIDTH);
        g.lineTo(sx - cos * 4 + sin * VISUAL_WIDTH, sy - sin * 4 - cos * VISUAL_WIDTH);
        g.lineTo(sx + cos * VISUAL_LENGTH, sy + sin * VISUAL_LENGTH);
        g.endFill();

        // Flame trail
        g.beginFill(0xFFCC00, 0.8);
        g.moveTo(sx - cos * 4, sy - sin * 4);
        g.lineTo(sx - cos * 10 - sin * 2, sy - sin * 10 + cos * 2);
        g.lineTo(sx - cos * 10 + sin * 2, sy - sin * 10 - cos * 2);
        g.endFill();
    }
}
