class Main extends flash.display.Sprite {
    private var state:String; // "menu", "racing", "results"
    private var menuScreen:MenuScreen;
    private var raceScreen:RaceScreen;
    private var resultsScreen:ResultsScreen;
    private var currentTrack:Int;
    private var sound:SoundManager;

    // Fade transition
    private var fadeOverlay:flash.display.Shape;
    private var fadeState:String; // "", "out", "in"
    private var fadeAlpha:Float;
    private var pendingAction:String; // "race", "menu", "results"
    private var pendingTrack:Int;
    private var pendingResults:Array<{name:String, time:Float, bestLap:Float, color:Int}>;
    private var pendingTrackName:String;
    private var lastFadeTick:Int;

    private static inline var FADE_SPEED:Float = 2.5; // ~0.4s per fade

    public function new() {
        super();
        state = "menu";
        currentTrack = 0;
        fadeState = "";
        fadeAlpha = 0;
        pendingAction = "";
        pendingTrack = 0;
        pendingResults = null;
        pendingTrackName = "";

        sound = new SoundManager();

        // Fade overlay (always on top)
        fadeOverlay = new flash.display.Shape();
        fadeOverlay.graphics.beginFill(0x000000);
        fadeOverlay.graphics.drawRect(0, 0, 800, 600);
        fadeOverlay.graphics.endFill();
        fadeOverlay.alpha = 1; // Start black, fade in

        showMenuImmediate();

        // Fade in from black on first load
        fadeState = "in";
        lastFadeTick = flash.Lib.getTimer();

        addChild(fadeOverlay); // Must be on top

        // Input listeners on stage
        flash.Lib.current.stage.addEventListener(flash.events.KeyboardEvent.KEY_DOWN, onKeyDown);
        flash.Lib.current.stage.addEventListener(flash.events.KeyboardEvent.KEY_UP, onKeyUp);
        flash.Lib.current.stage.addEventListener(flash.events.MouseEvent.CLICK, onClick);
        flash.Lib.current.stage.addEventListener(flash.events.Event.ENTER_FRAME, onEnterFrame);
        flash.Lib.current.stage.focus = flash.Lib.current.stage;
    }

    private function showMenuImmediate():Void {
        cleanup();
        state = "menu";
        menuScreen = new MenuScreen(this);
        sound.startMenuMusic();
        ensureOverlayOnTop();
    }

    private function startRaceImmediate(trackIndex:Int):Void {
        sound.stopMenuMusic();
        cleanup();
        currentTrack = trackIndex;
        state = "racing";
        raceScreen = new RaceScreen(this, trackIndex, sound);
        ensureOverlayOnTop();
    }

    private function showResultsImmediate(results:Array<{name:String, time:Float, bestLap:Float, color:Int}>, trackName:String):Void {
        cleanup();
        state = "results";
        resultsScreen = new ResultsScreen(this, results, trackName);
        sound.startMenuMusic();
        ensureOverlayOnTop();
    }

    private function ensureOverlayOnTop():Void {
        if (fadeOverlay.parent != null) {
            fadeOverlay.parent.removeChild(fadeOverlay);
        }
        addChild(fadeOverlay);
    }

    private function transitionTo(action:String, trackIndex:Int, results:Array<{name:String, time:Float, bestLap:Float, color:Int}>, trackName:String):Void {
        if (fadeState != "") return; // Already transitioning
        pendingAction = action;
        pendingTrack = trackIndex;
        pendingResults = results;
        pendingTrackName = trackName;
        fadeState = "out";
        fadeAlpha = 0;
        lastFadeTick = flash.Lib.getTimer();
    }

    private function cleanup():Void {
        if (menuScreen != null) { menuScreen.destroy(); menuScreen = null; }
        if (raceScreen != null) { raceScreen.destroy(); raceScreen = null; }
        if (resultsScreen != null) { resultsScreen.destroy(); resultsScreen = null; }
    }

    private function onKeyDown(e:flash.events.KeyboardEvent):Void {
        if (fadeState != "") return;
        switch (state) {
            case "menu":
                menuScreen.handleKey(e.keyCode);
            case "racing":
                raceScreen.onKeyDown(e.keyCode);
            case "results":
                resultsScreen.handleKey(e.keyCode);
        }
    }

    private function onKeyUp(e:flash.events.KeyboardEvent):Void {
        if (state == "racing") {
            raceScreen.onKeyUp(e.keyCode);
        }
    }

    private function onClick(e:flash.events.MouseEvent):Void {
        if (fadeState != "") return;
        switch (state) {
            case "menu":
                menuScreen.handleClick(e.stageX, e.stageY);
            case "results":
                resultsScreen.handleClick(e.stageX, e.stageY);
        }
    }

    private function onEnterFrame(e:flash.events.Event):Void {
        // Handle fade transitions
        if (fadeState != "") {
            var now = flash.Lib.getTimer();
            var dt = (now - lastFadeTick) / 1000.0;
            lastFadeTick = now;
            if (dt > 0.1) dt = 0.1;

            if (fadeState == "out") {
                fadeAlpha += FADE_SPEED * dt;
                if (fadeAlpha >= 1.0) {
                    fadeAlpha = 1.0;
                    // Execute the pending transition
                    switch (pendingAction) {
                        case "race":
                            startRaceImmediate(pendingTrack);
                        case "menu":
                            showMenuImmediate();
                        case "results":
                            showResultsImmediate(pendingResults, pendingTrackName);
                    }
                    fadeState = "in";
                }
                fadeOverlay.alpha = fadeAlpha;
            } else if (fadeState == "in") {
                fadeAlpha -= FADE_SPEED * dt;
                if (fadeAlpha <= 0) {
                    fadeAlpha = 0;
                    fadeState = "";
                }
                fadeOverlay.alpha = fadeAlpha;
            }
            // Still tick the race during fade-in so countdown runs
            if (state == "racing" && fadeState == "in") {
                raceScreen.tick();
            }
            return;
        }

        switch (state) {
            case "menu":
                if (menuScreen.startRace) {
                    var idx = menuScreen.selectedTrack;
                    transitionTo("race", idx, null, "");
                }
            case "racing":
                raceScreen.tick();
                if (raceScreen.quitToMenu) {
                    transitionTo("menu", 0, null, "");
                } else if (raceScreen.raceFinished) {
                    var trackName = TrackData.get(currentTrack).name;
                    transitionTo("results", 0, raceScreen.results, trackName);
                }
            case "results":
                if (resultsScreen.action == "again") {
                    transitionTo("race", currentTrack, null, "");
                } else if (resultsScreen.action == "menu") {
                    transitionTo("menu", 0, null, "");
                }
        }
    }

    public static function main():Void {
        flash.Lib.current.addChild(new Main());
    }
}
