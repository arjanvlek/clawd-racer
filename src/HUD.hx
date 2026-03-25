class HUD {
    private var sprite:flash.display.Sprite;
    private var lapText:flash.text.TextField;
    private var timeText:flash.text.TextField;
    private var posText:flash.text.TextField;
    private var lapTimeText:flash.text.TextField;
    private var bestLapText:flash.text.TextField;
    private var speedText:flash.text.TextField;
    private var countdownText:flash.text.TextField;
    private var effectText:flash.text.TextField;
    private var rocketLabel:flash.text.TextField;

    private var rocketCount:Int;
    private var activeEffect:String;
    private var effectTimer:Float;

    public function new(parent:flash.display.Sprite) {
        sprite = new flash.display.Sprite();
        parent.addChild(sprite);

        rocketCount = 0;
        activeEffect = "";
        effectTimer = 0;

        var fmt = new flash.text.TextFormat();
        fmt.font = "_sans";
        fmt.color = 0xFFFFFF;
        fmt.size = 14;
        fmt.bold = true;

        lapText = makeField(10, 10, 200, fmt);
        timeText = makeField(10, 30, 200, fmt);
        posText = makeField(10, 50, 200, fmt);
        lapTimeText = makeField(10, 70, 200, fmt);
        bestLapText = makeField(10, 90, 200, fmt);

        var speedFmt = new flash.text.TextFormat();
        speedFmt.font = "_sans";
        speedFmt.color = 0x00FF00;
        speedFmt.size = 16;
        speedFmt.bold = true;
        speedFmt.align = flash.text.TextFormatAlign.RIGHT;
        speedText = makeField(600, 10, 190, speedFmt);

        var cdFmt = new flash.text.TextFormat();
        cdFmt.font = "_sans";
        cdFmt.color = 0xFFFF00;
        cdFmt.size = 72;
        cdFmt.bold = true;
        cdFmt.align = flash.text.TextFormatAlign.CENTER;
        countdownText = makeField(200, 230, 400, cdFmt);
        countdownText.height = 100;
        countdownText.visible = false;

        // Effect indicator text (bottom-center)
        var effectFmt = new flash.text.TextFormat();
        effectFmt.font = "_sans";
        effectFmt.color = 0xFFFFFF;
        effectFmt.size = 14;
        effectFmt.bold = true;
        effectFmt.align = flash.text.TextFormatAlign.CENTER;
        effectText = makeField(340, 572, 120, effectFmt);
        effectText.visible = false;

        // Rocket "SPACE" label (bottom-left)
        var rocketFmt = new flash.text.TextFormat();
        rocketFmt.font = "_sans";
        rocketFmt.color = 0xFFFFFF;
        rocketFmt.size = 9;
        rocketFmt.bold = true;
        rocketFmt.align = flash.text.TextFormatAlign.CENTER;
        rocketLabel = makeField(5, 580, 55, rocketFmt);
        rocketLabel.text = "SPACE";
        rocketLabel.visible = false;
    }

    private function makeField(x:Float, y:Float, w:Float, fmt:flash.text.TextFormat):flash.text.TextField {
        var tf = new flash.text.TextField();
        tf.x = x;
        tf.y = y;
        tf.width = w;
        tf.height = 30;
        tf.selectable = false;
        tf.defaultTextFormat = fmt;
        tf.textColor = fmt.color != null ? cast(fmt.color, Int) : 0xFFFFFF;
        sprite.addChild(tf);
        return tf;
    }

    public function update(lap:Int, totalLaps:Int, raceTime:Float, position:Int, totalCars:Int, speed:Float, currentLapTime:Float, bestLapTime:Float):Void {
        lapText.text = "Lap: " + lap + " / " + totalLaps;
        timeText.text = "Time: " + formatTime(raceTime);
        posText.text = "Pos: " + position + " / " + totalCars;
        lapTimeText.text = "Lap Time: " + formatTime(currentLapTime);
        bestLapText.text = bestLapTime < 999990 ? "Best Lap: " + formatTime(bestLapTime) : "Best Lap: --:--.---";
        speedText.text = Std.string(Std.int(Math.abs(speed) * 0.6)) + " km/h";
    }

    public function updatePowerupDisplay(rocketNum:Int, effect:String, effectTime:Float):Void {
        rocketCount = rocketNum;
        activeEffect = effect;
        effectTimer = effectTime;

        rocketLabel.visible = rocketNum > 0;
        if (rocketNum > 1) {
            rocketLabel.text = "SPACE x" + Std.string(rocketNum);
        } else {
            rocketLabel.text = "SPACE";
        }

        if (effect != "") {
            effectText.visible = true;
            var timeStr = Std.string(Std.int(effectTime * 10) / 10);
            if (effect == "speed") {
                effectText.textColor = 0x33FF33;
                effectText.text = "BOOST " + timeStr + "s";
            } else if (effect == "snail") {
                effectText.textColor = 0xFF3333;
                effectText.text = "SLOW " + timeStr + "s";
            } else if (effect == "stun") {
                effectText.textColor = 0xFFFF00;
                effectText.text = "STUNNED " + timeStr + "s";
            }
        } else {
            effectText.visible = false;
        }
    }

    public function showCountdown(text:String):Void {
        countdownText.text = text;
        countdownText.visible = true;
    }

    public function hideCountdown():Void {
        countdownText.visible = false;
    }

    public function drawBackground():Void {
        var g = sprite.graphics;
        g.clear();
        g.beginFill(0x000000, 0.5);
        g.drawRect(5, 5, 210, 110);
        g.endFill();
        g.beginFill(0x000000, 0.5);
        g.drawRect(595, 5, 200, 30);
        g.endFill();
        // Countdown background
        if (countdownText.visible) {
            g.beginFill(0x000000, 0.6);
            g.drawRect(300, 225, 200, 110);
            g.endFill();
        }
        // Rocket icon (bottom-left)
        if (rocketCount > 0) {
            g.beginFill(0x000000, 0.5);
            g.drawRect(5, 540, 55, 55);
            g.endFill();
            // Rocket shape
            var ix:Float = 32;
            var iy:Float = 560;
            g.beginFill(0xFF3300);
            g.moveTo(ix, iy - 12);
            g.lineTo(ix + 7, iy + 7);
            g.lineTo(ix - 7, iy + 7);
            g.lineTo(ix, iy - 12);
            g.endFill();
            // Count badge (top-right of icon box)
            if (rocketCount > 1) {
                g.beginFill(0xFFFFFF, 0.9);
                g.drawCircle(50, 548, 8);
                g.endFill();
            }
        }
        // Effect indicator background (bottom-center)
        if (activeEffect != "") {
            var color:Int = 0x000000;
            if (activeEffect == "speed") color = 0x33FF33;
            else if (activeEffect == "snail") color = 0xFF3333;
            else if (activeEffect == "stun") color = 0xFFFF00;
            g.beginFill(color, 0.3);
            g.drawRect(340, 568, 120, 25);
            g.endFill();
        }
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
}
