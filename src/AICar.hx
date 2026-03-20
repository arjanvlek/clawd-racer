class AICar {
    public var car:Car;
    private var waypoints:Array<{x:Float, y:Float}>;
    private var currentWP:Int;
    private var stuckTimer:Float;
    private var lastProgress:Float;

    public function new(x:Float, y:Float, angle:Float, color:Int, name:String, speedMult:Float, waypoints:Array<{x:Float, y:Float}>) {
        car = new Car(x, y, angle, color, name);
        car.speedMult = speedMult;
        this.waypoints = waypoints;
        currentWP = 1;
        stuckTimer = 0;
        lastProgress = 0;
    }

    public function update(allCars:Array<Car>, onTrack:Bool, dt:Float):Void {
        if (car.finished) return;

        var wp = waypoints[currentWP];
        var dx = wp.x - car.x;
        var dy = wp.y - car.y;
        var dist = Math.sqrt(dx * dx + dy * dy);

        // Advance waypoint when close enough
        if (dist < 50) {
            currentWP = (currentWP + 1) % waypoints.length;
            wp = waypoints[currentWP];
            dx = wp.x - car.x;
            dy = wp.y - car.y;
            dist = Math.sqrt(dx * dx + dy * dy);
        }

        // Steer toward waypoint
        var targetAngle = Math.atan2(dy, dx);
        var angleDiff = MathUtil.angleDiff(car.angle, targetAngle);
        var steerInput = MathUtil.clamp(angleDiff * 2.5, -1, 1);

        // Look ahead for sharp turns
        var lookAhead = (currentWP + 2) % waypoints.length;
        var laWP = waypoints[lookAhead];
        var laDx = laWP.x - wp.x;
        var laDy = laWP.y - wp.y;
        var laAngle = Math.atan2(laDy, laDx);
        var curDir = Math.atan2(dy, dx);
        var sharpness = Math.abs(MathUtil.angleDiff(curDir, laAngle));

        // Smooth throttle - only ease off for genuinely sharp turns
        var throttle:Float = 1.0;
        if (sharpness > 0.8 && dist < 120) {
            throttle = 0.7; // Ease off for sharp turns
        } else if (sharpness > 1.2 && dist < 180) {
            throttle = 0.5; // Harder braking only for very sharp turns
        }
        if (Math.abs(angleDiff) > 1.5) {
            throttle = 0.6; // Significantly off course
        }

        // Simple avoidance of other cars
        for (other in allCars) {
            if (other == car) continue;
            var odx = other.x - car.x;
            var ody = other.y - car.y;
            var od = Math.sqrt(odx * odx + ody * ody);
            if (od < 60 && od > 0) {
                var dotAhead = odx * Math.cos(car.angle) + ody * Math.sin(car.angle);
                if (dotAhead > 0) {
                    var crossProduct = odx * Math.sin(car.angle) - ody * Math.cos(car.angle);
                    steerInput += crossProduct > 0 ? -0.4 : 0.4;
                }
            }
        }

        // Stuck detection
        var progress = car.x + car.y;
        if (Math.abs(progress - lastProgress) < 2) {
            stuckTimer += dt;
        } else {
            stuckTimer = 0;
        }
        lastProgress = progress;

        if (stuckTimer > 2.0) {
            throttle = 1.0;
            steerInput = steerInput * 0.5 + 0.5;
            stuckTimer = 0;
        }

        var handbrake = sharpness > 1.2 && dist < 60;

        car.applyPhysics(throttle, steerInput, handbrake, onTrack, dt);
    }
}
