class Checkpoint {
    public var totalLaps:Int;
    private var waypoints:Array<{x:Float, y:Float}>;
    private var checkpointIndices:Array<Int>;
    private var halfWidth:Float;

    public function new(waypoints:Array<{x:Float, y:Float}>, checkpointIndices:Array<Int>, halfWidth:Float, totalLaps:Int) {
        this.waypoints = waypoints;
        this.checkpointIndices = checkpointIndices;
        this.halfWidth = halfWidth;
        this.totalLaps = totalLaps;
    }

    // Returns {lap, nextCheckpoint, finished} after checking if car crossed any checkpoint
    public function check(prevX:Float, prevY:Float, curX:Float, curY:Float, currentLap:Int, nextCheckpoint:Int):{lap:Int, nextCp:Int, finished:Bool, crossedStart:Bool} {
        var cpIdx = checkpointIndices[nextCheckpoint];
        var nextIdx = (cpIdx + 1) % waypoints.length;
        var wp = waypoints[cpIdx];
        var wpNext = waypoints[nextIdx];

        // Build a checkpoint line perpendicular to the track at this waypoint
        var dx = wpNext.x - wp.x;
        var dy = wpNext.y - wp.y;
        var len = Math.sqrt(dx * dx + dy * dy);
        if (len == 0) return {lap: currentLap, nextCp: nextCheckpoint, finished: false, crossedStart: false};
        var nx = -dy / len;
        var ny = dx / len;

        var lineX1 = wp.x + nx * halfWidth * 2;
        var lineY1 = wp.y + ny * halfWidth * 2;
        var lineX2 = wp.x - nx * halfWidth * 2;
        var lineY2 = wp.y - ny * halfWidth * 2;

        if (MathUtil.lineSegmentsIntersect(prevX, prevY, curX, curY, lineX1, lineY1, lineX2, lineY2)) {
            nextCheckpoint++;
            var crossedStart = false;
            if (nextCheckpoint >= checkpointIndices.length) {
                nextCheckpoint = 0;
                currentLap++;
                crossedStart = true;
                if (currentLap > totalLaps) {
                    return {lap: currentLap, nextCp: nextCheckpoint, finished: true, crossedStart: true};
                }
            }
            return {lap: currentLap, nextCp: nextCheckpoint, finished: false, crossedStart: crossedStart};
        }

        return {lap: currentLap, nextCp: nextCheckpoint, finished: false, crossedStart: false};
    }

    // Get progress value for position ranking (higher = further ahead)
    public function getProgress(lap:Int, nextCheckpoint:Int, x:Float, y:Float):Float {
        var baseProg:Float = (lap - 1) * checkpointIndices.length + nextCheckpoint;
        // Add fractional progress toward next checkpoint
        if (nextCheckpoint < checkpointIndices.length) {
            var cpIdx = checkpointIndices[nextCheckpoint];
            var wp = waypoints[cpIdx];
            var d = MathUtil.dist(x, y, wp.x, wp.y);
            // Closer to checkpoint = more progress, normalize roughly
            baseProg += MathUtil.clamp(1.0 - d / 500.0, 0, 0.99);
        }
        return baseProg;
    }
}
