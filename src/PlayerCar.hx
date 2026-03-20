class PlayerCar {
    public var car:Car;
    private var keysDown:Map<Int, Bool>;

    public function new(x:Float, y:Float, angle:Float) {
        car = new Car(x, y, angle, 0x00CC00, "Player");
        car.isPlayer = true;
        keysDown = new Map<Int, Bool>();
    }

    public function onKeyDown(code:Int):Void {
        keysDown.set(code, true);
    }

    public function onKeyUp(code:Int):Void {
        keysDown.set(code, false);
    }

    public function isKey(code:Int):Bool {
        var v = keysDown.get(code);
        return v != null && v;
    }

    public function update(onTrack:Bool, dt:Float):Void {
        if (car.finished) return;

        var throttle:Float = 0;
        var steer:Float = 0;
        var handbrake = false;

        // W or Up
        if (isKey(87) || isKey(38)) throttle += 1;
        // S or Down
        if (isKey(83) || isKey(40)) throttle -= 1;
        // A or Left
        if (isKey(65) || isKey(37)) steer -= 1;
        // D or Right
        if (isKey(68) || isKey(39)) steer += 1;
        // Space = handbrake
        if (isKey(32)) handbrake = true;

        car.applyPhysics(throttle, steer, handbrake, onTrack, dt);
    }
}
