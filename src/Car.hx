class Car {
    public var x:Float;
    public var y:Float;
    public var angle:Float;
    public var speed:Float;
    public var color:Int;
    public var name:String;
    public var lap:Int;
    public var nextCheckpoint:Int;
    public var finished:Bool;
    public var finishTime:Float;
    public var position:Int;
    public var bestLapTime:Float;
    public var currentLapStart:Float;
    public var prevX:Float;
    public var prevY:Float;
    public var isPlayer:Bool;

    // Power-up state
    public var rockets:Int;
    public var speedBoostTimer:Float;
    public var snailTimer:Float;
    public var stunTimer:Float;

    private static inline var MAX_SPEED:Float = 350;
    private static inline var REVERSE_MAX:Float = 105;
    private static inline var ACCEL:Float = 300;
    private static inline var BRAKE_DECEL:Float = 400;
    private static inline var FRICTION:Float = 2.0;
    private static inline var STEER_RATE:Float = 3.0;
    private static inline var HANDBRAKE_STEER_MULT:Float = 1.5;
    private static inline var HANDBRAKE_DRAG:Float = 5.0;
    private static inline var OFF_TRACK_DRAG:Float = 8.0;

    private static inline var SPEED_BOOST_DURATION:Float = 3.0;
    private static inline var SPEED_BOOST_MULT:Float = 1.5;
    private static inline var SNAIL_DURATION:Float = 3.0;
    private static inline var SNAIL_MULT:Float = 0.5;
    private static inline var STUN_DURATION:Float = 3.0;

    public var speedMult:Float;

    public function new(x:Float, y:Float, angle:Float, color:Int, name:String) {
        this.x = x;
        this.y = y;
        this.angle = angle;
        this.speed = 0;
        this.color = color;
        this.name = name;
        this.lap = 1;
        this.nextCheckpoint = 1;
        this.finished = false;
        this.finishTime = 0;
        this.position = 0;
        this.bestLapTime = 999999;
        this.currentLapStart = 0;
        this.prevX = x;
        this.prevY = y;
        this.isPlayer = false;
        this.speedMult = 1.0;
        this.rockets = 0;
        this.speedBoostTimer = 0;
        this.snailTimer = 0;
        this.stunTimer = 0;
    }

    public function tickEffects(dt:Float):Void {
        if (speedBoostTimer > 0) speedBoostTimer -= dt;
        if (snailTimer > 0) snailTimer -= dt;
        if (stunTimer > 0) stunTimer -= dt;
    }

    public function applyPowerup(type:String):Void {
        switch (type) {
            case "speed":
                speedBoostTimer = SPEED_BOOST_DURATION;
                snailTimer = 0;
            case "rocket":
                rockets++;
            case "snail":
                snailTimer = SNAIL_DURATION;
                speedBoostTimer = 0;
        }
    }

    public function applyPhysics(throttle:Float, steerInput:Float, handbrake:Bool, onTrack:Bool, dt:Float):Void {
        prevX = x;
        prevY = y;

        // Stunned: rapid deceleration, no control
        if (stunTimer > 0) {
            speed *= (1 - 5.0 * dt); // rapid decel
            x += Math.cos(angle) * speed * dt;
            y += Math.sin(angle) * speed * dt;
            return;
        }

        // Power-up effect multiplier (affects accel + max speed)
        var effectMult:Float = 1.0;
        if (speedBoostTimer > 0) effectMult = SPEED_BOOST_MULT;
        else if (snailTimer > 0) effectMult = SNAIL_MULT;

        // Acceleration / braking
        if (throttle > 0) {
            speed += ACCEL * effectMult * throttle * dt;
        } else if (throttle < 0) {
            if (speed > 10) {
                speed -= BRAKE_DECEL * (-throttle) * dt;
            } else {
                speed += ACCEL * throttle * 0.3 * dt; // Reverse
            }
        }

        // Friction
        var drag = onTrack ? FRICTION : OFF_TRACK_DRAG;
        if (handbrake) drag = HANDBRAKE_DRAG;
        speed *= (1 - drag * dt);

        // Speed limits
        var maxSpd = MAX_SPEED * speedMult * effectMult;
        if (speed > maxSpd) speed = maxSpd;
        if (speed < -REVERSE_MAX * speedMult) speed = -REVERSE_MAX * speedMult;

        // Steering (proportional to speed)
        var speedFactor = MathUtil.clamp(Math.abs(speed) / 150.0, 0, 1);
        var steerMult = handbrake ? HANDBRAKE_STEER_MULT : 1.0;
        angle += steerInput * STEER_RATE * speedFactor * steerMult * dt * (speed >= 0 ? 1 : -1);

        // Move
        x += Math.cos(angle) * speed * dt;
        y += Math.sin(angle) * speed * dt;
    }

    public function collideWith(other:Car):Void {
        var dx = other.x - x;
        var dy = other.y - y;
        var d = Math.sqrt(dx * dx + dy * dy);
        var minDist:Float = 22;
        if (d < minDist && d > 0) {
            var nx = dx / d;
            var ny = dy / d;
            // Push apart fully plus extra margin to prevent re-overlap
            var overlap = minDist - d + 2;
            x -= nx * overlap * 0.5;
            y -= ny * overlap * 0.5;
            other.x += nx * overlap * 0.5;
            other.y += ny * overlap * 0.5;
            // Both cars lose significant speed on collision
            speed *= 0.4;
            other.speed *= 0.4;
        }
    }

    public function draw(g:flash.display.Graphics, camX:Float, camY:Float):Void {
        var sx = x - camX;
        var sy = y - camY;
        var cos = Math.cos(angle);
        var sin = Math.sin(angle);

        // Car body (rectangle 20x12)
        var hw:Float = 10;
        var hh:Float = 6;
        var corners = [
            {x: sx + cos * hw - sin * hh, y: sy + sin * hw + cos * hh},
            {x: sx + cos * hw + sin * hh, y: sy + sin * hw - cos * hh},
            {x: sx - cos * hw + sin * hh, y: sy - sin * hw - cos * hh},
            {x: sx - cos * hw - sin * hh, y: sy - sin * hw + cos * hh}
        ];

        g.beginFill(color);
        g.moveTo(corners[0].x, corners[0].y);
        g.lineTo(corners[1].x, corners[1].y);
        g.lineTo(corners[2].x, corners[2].y);
        g.lineTo(corners[3].x, corners[3].y);
        g.lineTo(corners[0].x, corners[0].y);
        g.endFill();

        // Windshield (small darker rectangle at front)
        g.beginFill(0x333333);
        var wOff:Float = 5;
        var ww:Float = 3;
        var wh:Float = 4;
        var cx = sx + cos * wOff;
        var cy = sy + sin * wOff;
        g.moveTo(cx + cos * ww - sin * wh, cy + sin * ww + cos * wh);
        g.lineTo(cx + cos * ww + sin * wh, cy + sin * ww - cos * wh);
        g.lineTo(cx - cos * ww + sin * wh, cy - sin * ww - cos * wh);
        g.lineTo(cx - cos * ww - sin * wh, cy - sin * ww + cos * wh);
        g.endFill();

        // Power-up effect ring
        if (speedBoostTimer > 0) {
            g.lineStyle(2, 0x33FF33, 0.7);
            g.drawCircle(sx, sy, 14);
            g.lineStyle();
        } else if (snailTimer > 0) {
            g.lineStyle(2, 0xFF3333, 0.7);
            g.drawCircle(sx, sy, 14);
            g.lineStyle();
        } else if (stunTimer > 0) {
            g.lineStyle(2, 0xFFFF00, 0.8);
            g.drawCircle(sx, sy, 14);
            g.lineStyle();
        }
    }
}
