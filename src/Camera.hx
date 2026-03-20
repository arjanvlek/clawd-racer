class Camera {
    public var x:Float;
    public var y:Float;
    public var viewW:Float;
    public var viewH:Float;

    private var worldW:Float;
    private var worldH:Float;

    public function new(viewW:Float, viewH:Float, worldW:Float, worldH:Float) {
        this.viewW = viewW;
        this.viewH = viewH;
        this.worldW = worldW;
        this.worldH = worldH;
        this.x = 0;
        this.y = 0;
    }

    public function follow(targetX:Float, targetY:Float, dt:Float):Void {
        var desiredX = targetX - viewW / 2;
        var desiredY = targetY - viewH / 2;
        x = MathUtil.lerp(x, desiredX, MathUtil.clamp(5 * dt, 0, 1));
        y = MathUtil.lerp(y, desiredY, MathUtil.clamp(5 * dt, 0, 1));
        // Clamp to world bounds
        if (x < 0) x = 0;
        if (y < 0) y = 0;
        if (x > worldW - viewW) x = worldW - viewW;
        if (y > worldH - viewH) y = worldH - viewH;
    }

    public inline function screenX(worldX:Float):Float {
        return worldX - x;
    }

    public inline function screenY(worldY:Float):Float {
        return worldY - y;
    }
}
