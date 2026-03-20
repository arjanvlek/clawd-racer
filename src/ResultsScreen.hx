class ResultsScreen {
    private var sprite:flash.display.Sprite;
    public var action:String; // "again", "menu", or ""

    public function new(parent:flash.display.Sprite, results:Array<{name:String, time:Float, bestLap:Float, color:Int}>, trackName:String) {
        sprite = new flash.display.Sprite();
        parent.addChild(sprite);
        action = "";
        draw(results, trackName);
    }

    private function draw(results:Array<{name:String, time:Float, bestLap:Float, color:Int}>, trackName:String):Void {
        var g = sprite.graphics;

        // Background
        g.beginFill(0x1a1a2e, 0.95);
        g.drawRect(0, 0, 800, 600);
        g.endFill();

        // Title
        addText("RACE RESULTS", 250, 30, 300, 50, 32, 0x00FF00);

        // Track name
        addText(trackName, 300, 75, 200, 30, 16, 0xFF6600);

        // Results table
        addText("POS", 120, 130, 50, 25, 14, 0xCCCCCC);
        addText("DRIVER", 190, 130, 150, 25, 14, 0xCCCCCC);
        addText("TOTAL TIME", 380, 130, 150, 25, 14, 0xCCCCCC);
        addText("BEST LAP", 550, 130, 150, 25, 14, 0xCCCCCC);

        // Separator line
        g.beginFill(0x444444);
        g.drawRect(120, 155, 560, 1);
        g.endFill();

        for (i in 0...results.length) {
            var r = results[i];
            var y = 170 + i * 45;
            var isPlayer = r.name == "Player";

            // Highlight player row
            if (isPlayer) {
                g.beginFill(0x003300, 0.5);
                g.drawRect(115, y - 5, 570, 35);
                g.endFill();
            }

            var textColor = isPlayer ? 0x00FF00 : 0xFFFFFF;

            // Position
            var posStr = Std.string(i + 1);
            var suffix = switch (i) {
                case 0: "st";
                case 1: "nd";
                case 2: "rd";
                default: "th";
            };
            addText(posStr + suffix, 130, y, 50, 30, 18, textColor);

            // Color swatch
            g.beginFill(r.color);
            g.drawRect(190, y + 3, 15, 15);
            g.endFill();

            // Name
            addText(r.name, 215, y, 150, 25, 16, textColor);

            // Total time
            addText(formatTime(r.time), 380, y, 150, 25, 16, textColor);

            // Best lap
            var lapStr = r.bestLap < 999990 ? formatTime(r.bestLap) : "--:--.---";
            addText(lapStr, 550, y, 150, 25, 16, textColor);
        }

        // Buttons
        // Race Again button
        g.beginFill(0x006600);
        g.lineStyle(2, 0x00FF00);
        g.drawRect(200, 450, 160, 50);
        g.endFill();
        g.lineStyle();
        addText("Race Again", 220, 460, 140, 30, 18, 0xFFFFFF);

        // Main Menu button
        g.beginFill(0x660000);
        g.lineStyle(2, 0xFF6600);
        g.drawRect(440, 450, 160, 50);
        g.endFill();
        g.lineStyle();
        addText("Main Menu", 465, 460, 140, 30, 18, 0xFFFFFF);

        // Instructions
        addText("Press R to Race Again  |  Press M for Main Menu", 220, 520, 400, 25, 12, 0x888888);
    }

    private function addText(text:String, x:Int, y:Int, w:Int, h:Int, size:Int, color:Int):Void {
        var tf = new flash.text.TextField();
        tf.x = x;
        tf.y = y;
        tf.width = w;
        tf.height = h;
        tf.selectable = false;
        var fmt = new flash.text.TextFormat();
        fmt.font = "_sans";
        fmt.size = size;
        fmt.color = color;
        fmt.bold = true;
        tf.defaultTextFormat = fmt;
        tf.text = text;
        sprite.addChild(tf);
    }

    public function handleClick(mx:Float, my:Float):Void {
        if (mx >= 200 && mx <= 360 && my >= 450 && my <= 500) {
            action = "again";
        } else if (mx >= 440 && mx <= 600 && my >= 450 && my <= 500) {
            action = "menu";
        }
    }

    public function handleKey(code:Int):Void {
        if (code == 82) action = "again"; // R
        if (code == 77) action = "menu";  // M
    }

    private function formatTime(t:Float):String {
        if (t < 0) t = 0;
        var mins = Std.int(t / 60);
        var secs = Std.int(t) % 60;
        var ms = Std.int((t - Std.int(t)) * 1000);
        var minStr = mins < 10 ? "0" + Std.string(mins) : Std.string(mins);
        var secStr = secs < 10 ? "0" + Std.string(secs) : Std.string(secs);
        var msStr = ms < 100 ? (ms < 10 ? "00" + Std.string(ms) : "0" + Std.string(ms)) : Std.string(ms);
        return minStr + ":" + secStr + "." + msStr;
    }

    public function destroy():Void {
        if (sprite.parent != null) {
            sprite.parent.removeChild(sprite);
        }
    }
}
