class PauseOverlay {
    private var sprite:flash.display.Sprite;

    public function new(parent:flash.display.Sprite) {
        sprite = new flash.display.Sprite();
        parent.addChild(sprite);

        var g = sprite.graphics;

        // Semi-transparent background
        g.beginFill(0x000000, 0.7);
        g.drawRect(0, 0, 800, 600);
        g.endFill();

        // Pause box
        g.beginFill(0x1a1a2e, 0.95);
        g.lineStyle(2, 0x00FF00);
        g.drawRect(250, 200, 300, 200);
        g.endFill();
        g.lineStyle();

        var title = new flash.text.TextField();
        title.x = 300;
        title.y = 230;
        title.width = 200;
        title.height = 50;
        title.selectable = false;
        var fmt = new flash.text.TextFormat();
        fmt.font = "_sans";
        fmt.size = 36;
        fmt.color = 0x00FF00;
        fmt.bold = true;
        fmt.align = flash.text.TextFormatAlign.CENTER;
        title.defaultTextFormat = fmt;
        title.text = "PAUSED";
        sprite.addChild(title);

        var hint = new flash.text.TextField();
        hint.x = 280;
        hint.y = 310;
        hint.width = 240;
        hint.height = 30;
        hint.selectable = false;
        var hfmt = new flash.text.TextFormat();
        hfmt.font = "_sans";
        hfmt.size = 14;
        hfmt.color = 0xCCCCCC;
        hfmt.align = flash.text.TextFormatAlign.CENTER;
        hint.defaultTextFormat = hfmt;
        hint.text = "Press ESC to resume";
        sprite.addChild(hint);

        var hint2 = new flash.text.TextField();
        hint2.x = 280;
        hint2.y = 340;
        hint2.width = 240;
        hint2.height = 30;
        hint2.selectable = false;
        hint2.defaultTextFormat = hfmt;
        hint2.text = "Press Q to quit race";
        sprite.addChild(hint2);
    }

    public function destroy():Void {
        if (sprite.parent != null) {
            sprite.parent.removeChild(sprite);
        }
    }
}
