class MathUtil {
    public static inline function lerp(a:Float, b:Float, t:Float):Float {
        return a + (b - a) * t;
    }

    public static function angleDiff(a:Float, b:Float):Float {
        var d = b - a;
        while (d > Math.PI) d -= 2 * Math.PI;
        while (d < -Math.PI) d += 2 * Math.PI;
        return d;
    }

    public static inline function clamp(v:Float, lo:Float, hi:Float):Float {
        return v < lo ? lo : (v > hi ? hi : v);
    }

    public static function distToSegment(px:Float, py:Float, ax:Float, ay:Float, bx:Float, by:Float):Float {
        var dx = bx - ax;
        var dy = by - ay;
        var lenSq = dx * dx + dy * dy;
        if (lenSq == 0) return Math.sqrt((px - ax) * (px - ax) + (py - ay) * (py - ay));
        var t = clamp(((px - ax) * dx + (py - ay) * dy) / lenSq, 0, 1);
        var projX = ax + t * dx;
        var projY = ay + t * dy;
        return Math.sqrt((px - projX) * (px - projX) + (py - projY) * (py - projY));
    }

    public static function closestPointOnSegment(px:Float, py:Float, ax:Float, ay:Float, bx:Float, by:Float):{x:Float, y:Float} {
        var dx = bx - ax;
        var dy = by - ay;
        var lenSq = dx * dx + dy * dy;
        if (lenSq == 0) return {x: ax, y: ay};
        var t = clamp(((px - ax) * dx + (py - ay) * dy) / lenSq, 0, 1);
        return {x: ax + t * dx, y: ay + t * dy};
    }

    public static function lineSegmentsIntersect(a1x:Float, a1y:Float, a2x:Float, a2y:Float, b1x:Float, b1y:Float, b2x:Float, b2y:Float):Bool {
        var d1x = a2x - a1x;
        var d1y = a2y - a1y;
        var d2x = b2x - b1x;
        var d2y = b2y - b1y;
        var cross = d1x * d2y - d1y * d2x;
        if (Math.abs(cross) < 0.0001) return false;
        var t = ((b1x - a1x) * d2y - (b1y - a1y) * d2x) / cross;
        var u = ((b1x - a1x) * d1y - (b1y - a1y) * d1x) / cross;
        return t >= 0 && t <= 1 && u >= 0 && u <= 1;
    }

    public static inline function dist(x1:Float, y1:Float, x2:Float, y2:Float):Float {
        var dx = x2 - x1;
        var dy = y2 - y1;
        return Math.sqrt(dx * dx + dy * dy);
    }
}
