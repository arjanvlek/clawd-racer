@:bitmap("images/menu_bg.jpg")
class MenuBgData extends flash.display.BitmapData {}

@:bitmap("images/logo.png")
class LogoData extends flash.display.BitmapData {}

class MenuScreen {
    private var sprite:flash.display.Sprite;
    public var selectedTrack:Int;
    public var startRace:Bool;

    // Layers for animation
    private var bgLayer:flash.display.Sprite;
    private var logoLayer:flash.display.Sprite;
    private var panelLayer:flash.display.Sprite;

    // Animation state
    private var animTime:Float;
    private var lastTick:Int;

    // Layout constants
    private static inline var PANEL_X:Float = 20;
    private static inline var PANEL_Y:Float = 30;
    private static inline var PANEL_W:Float = 470;
    private static inline var PANEL_H:Float = 545;
    private static inline var BTN_X:Float = 40;
    private static inline var BTN_W:Float = 430;
    private static inline var BTN_H:Float = 55;
    private static inline var BTN_START_Y:Float = 200;
    private static inline var BTN_SPACING:Float = 70;

    public function new(parent:flash.display.Sprite) {
        sprite = new flash.display.Sprite();
        parent.addChild(sprite);
        selectedTrack = -1;
        startRace = false;
        animTime = 0;
        lastTick = flash.Lib.getTimer();
        build();

        // Start animation
        flash.Lib.current.stage.addEventListener(flash.events.Event.ENTER_FRAME, onAnimFrame);
    }

    private function build():Void {
        // --- Layer 1: Background ---
        bgLayer = new flash.display.Sprite();
        bgLayer.alpha = 0;
        sprite.addChild(bgLayer);

        var bgData = new MenuBgData(800, 600);
        var bg = new flash.display.Bitmap(bgData);
        bgLayer.addChild(bg);

        // Subtle dark overlay on background
        var overlay = new flash.display.Shape();
        overlay.graphics.beginFill(0x000000, 0.25);
        overlay.graphics.drawRect(0, 0, 800, 600);
        overlay.graphics.endFill();
        bgLayer.addChild(overlay);

        // --- Layer 2: Logo (top-right) ---
        logoLayer = new flash.display.Sprite();
        logoLayer.alpha = 0;
        sprite.addChild(logoLayer);

        var logoData = new LogoData(320, 213);
        var logo = new flash.display.Bitmap(logoData);
        logo.smoothing = true;
        logo.x = 490;
        logo.y = 10;
        logoLayer.addChild(logo);

        // --- Layer 3: Panel + text ---
        panelLayer = new flash.display.Sprite();
        panelLayer.alpha = 0;
        panelLayer.cacheAsBitmap = true;
        sprite.addChild(panelLayer);

        var pg = panelLayer.graphics;

        // Panel background
        pg.beginFill(0x0a0a1e, 0.82);
        pg.drawRoundRect(PANEL_X, PANEL_Y, PANEL_W, PANEL_H, 16, 16);
        pg.endFill();
        pg.lineStyle(1, 0x00FF00, 0.3);
        pg.drawRoundRect(PANEL_X, PANEL_Y, PANEL_W, PANEL_H, 16, 16);
        pg.lineStyle();

        // Track buttons drawn on panel graphics
        var trackColors = [0x555588, 0x887744, 0x448844, 0x669944];
        for (i in 0...4) {
            var by:Float = BTN_START_Y + i * BTN_SPACING;
            pg.beginFill(trackColors[i], 0.85);
            pg.lineStyle(2, 0xFFFFFF, 0.4);
            pg.drawRoundRect(BTN_X, by, BTN_W, BTN_H, 8, 8);
            pg.endFill();
            pg.lineStyle();
        }

        // Title
        panelLayer.addChild(makeText("CLAWD RACER", Std.int(PANEL_X + 30), 70, 400, 60, 36, 0x00FF00));

        // Subtitle
        panelLayer.addChild(makeText("Select Your Track", Std.int(PANEL_X + 30), 160, 300, 30, 18, 0xFF6600));

        // Track labels
        var trackNames = ["City Circuit", "Desert Dash", "Jungle Run", "Country Road"];
        var trackDescs = [
            "Grid streets, tight corners",
            "Long straights, sweeping curves",
            "Narrow & winding, many turns",
            "Gentle rolling countryside"
        ];
        for (i in 0...4) {
            var by:Float = BTN_START_Y + i * BTN_SPACING;
            panelLayer.addChild(makeText(Std.string(i + 1), Std.int(BTN_X + 10), Std.int(by + 8), 40, 50, 28, 0xFFFFFF));
            panelLayer.addChild(makeText(trackNames[i], Std.int(BTN_X + 50), Std.int(by + 8), 300, 30, 18, 0xFFFFFF));
            panelLayer.addChild(makeText(trackDescs[i], Std.int(BTN_X + 50), Std.int(by + 33), 370, 25, 11, 0xCCCCCC));
        }

        // Controls / footer
        panelLayer.addChild(makeText("WASD/Arrows = Drive | Ctrl = Brake | Space = Rocket | ESC = Pause", Std.int(PANEL_X + 20), 495, 440, 25, 11, 0x999999));
        var fpVer = flash.system.Capabilities.version;
        var parts = fpVer.split(" ");
        var verNum = if (parts.length > 1) parts[1].split(",")[0] else fpVer;
        panelLayer.addChild(makeText("v1.0 - Flash Player " + verNum, Std.int(PANEL_X + 140), 525, 200, 20, 10, 0x666666));
        panelLayer.addChild(makeText("Press 1-4 to quick start", Std.int(PANEL_X + 20), 540, 200, 20, 10, 0x666666));
    }

    private function onAnimFrame(e:flash.events.Event):Void {
        var now = flash.Lib.getTimer();
        var dt = (now - lastTick) / 1000.0;
        lastTick = now;
        if (dt > 0.1) dt = 0.1;

        animTime += dt;

        // Stage 1: Background fade in (0 - 1s)
        if (animTime < 1.0) {
            bgLayer.alpha = animTime / 1.0;
        } else {
            bgLayer.alpha = 1.0;
        }

        // Stage 2: Logo fade in (0.8 - 1.8s)
        if (animTime < 0.8) {
            logoLayer.alpha = 0;
        } else if (animTime < 1.8) {
            logoLayer.alpha = (animTime - 0.8) / 1.0;
        } else {
            logoLayer.alpha = 1.0;
        }

        // Stage 3: Panel + text fade in (1.5 - 2.5s)
        if (animTime < 1.5) {
            panelLayer.alpha = 0;
        } else if (animTime < 2.5) {
            panelLayer.alpha = (animTime - 1.5) / 1.0;
        } else {
            panelLayer.alpha = 1.0;
            // Animation complete, remove listener
            flash.Lib.current.stage.removeEventListener(flash.events.Event.ENTER_FRAME, onAnimFrame);
        }
    }

    private function makeText(text:String, x:Int, y:Int, w:Int, h:Int, size:Int, color:Int):flash.text.TextField {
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
        return tf;
    }

    public function handleClick(mx:Float, my:Float):Void {
        if (panelLayer.alpha < 0.5) return; // Don't accept clicks during animation
        for (i in 0...4) {
            var by = BTN_START_Y + i * BTN_SPACING;
            if (mx >= BTN_X && mx <= BTN_X + BTN_W && my >= by && my <= by + BTN_H) {
                selectedTrack = i;
                startRace = true;
                return;
            }
        }
    }

    public function handleKey(code:Int):Void {
        if (panelLayer.alpha < 0.5) return;
        if (code >= 49 && code <= 52) {
            selectedTrack = code - 49;
            startRace = true;
        }
    }

    public function destroy():Void {
        flash.Lib.current.stage.removeEventListener(flash.events.Event.ENTER_FRAME, onAnimFrame);
        if (sprite.parent != null) {
            sprite.parent.removeChild(sprite);
        }
    }
}
