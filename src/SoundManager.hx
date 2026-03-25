@:sound("sounds/engine_on_low.mp3")
class SndEngineOnLow extends flash.media.Sound {}

@:sound("sounds/engine_on_high.mp3")
class SndEngineOnHigh extends flash.media.Sound {}

@:sound("sounds/engine_off_low.mp3")
class SndEngineOffLow extends flash.media.Sound {}

@:sound("sounds/engine_off_high.mp3")
class SndEngineOffHigh extends flash.media.Sound {}

@:sound("sounds/collision.mp3")
class SndCollision extends flash.media.Sound {}

@:sound("sounds/screech.mp3")
class SndScreech extends flash.media.Sound {}

@:sound("sounds/beep.mp3")
class SndBeep extends flash.media.Sound {}

@:sound("sounds/beep_go.mp3")
class SndBeepGo extends flash.media.Sound {}

@:sound("sounds/menu_music.mp3")
class SndMenuMusic extends flash.media.Sound {}

@:sound("sounds/race_city.mp3")
class SndRaceCity extends flash.media.Sound {}

@:sound("sounds/race_desert.mp3")
class SndRaceDesert extends flash.media.Sound {}

@:sound("sounds/race_jungle.mp3")
class SndRaceJungle extends flash.media.Sound {}

@:sound("sounds/race_country.mp3")
class SndRaceCountry extends flash.media.Sound {}

@:sound("sounds/explosion.mp3")
class SndExplosion extends flash.media.Sound {}

@:sound("sounds/pickup.mp3")
class SndPickup extends flash.media.Sound {}

@:sound("sounds/boost.mp3")
class SndBoost extends flash.media.Sound {}

@:sound("sounds/rocket_fire.mp3")
class SndRocketFire extends flash.media.Sound {}

class SoundManager {
    // 4-layer engine: on_low, on_high, off_low, off_high
    private var chOnLow:flash.media.SoundChannel;
    private var chOnHigh:flash.media.SoundChannel;
    private var chOffLow:flash.media.SoundChannel;
    private var chOffHigh:flash.media.SoundChannel;
    private var menuMusicChannel:flash.media.SoundChannel;
    private var raceMusicChannel:flash.media.SoundChannel;

    private var sndOnLow:SndEngineOnLow;
    private var sndOnHigh:SndEngineOnHigh;
    private var sndOffLow:SndEngineOffLow;
    private var sndOffHigh:SndEngineOffHigh;
    private var collision:SndCollision;
    private var screech:SndScreech;
    private var beep:SndBeep;
    private var beepGo:SndBeepGo;
    private var menuMusic:SndMenuMusic;
    private var raceCity:SndRaceCity;
    private var raceDesert:SndRaceDesert;
    private var raceJungle:SndRaceJungle;
    private var raceCountry:SndRaceCountry;
    private var explosion:SndExplosion;
    private var pickup:SndPickup;
    private var boost:SndBoost;
    private var rocketFire:SndRocketFire;

    private var tOnLow:flash.media.SoundTransform;
    private var tOnHigh:flash.media.SoundTransform;
    private var tOffLow:flash.media.SoundTransform;
    private var tOffHigh:flash.media.SoundTransform;
    private var collisionCooldown:Float;
    private var screechCooldown:Float;
    private var explosionCooldown:Float;

    private static inline var BASE_VOL:Float = 0.4;

    public function new() {
        sndOnLow = new SndEngineOnLow();
        sndOnHigh = new SndEngineOnHigh();
        sndOffLow = new SndEngineOffLow();
        sndOffHigh = new SndEngineOffHigh();
        collision = new SndCollision();
        screech = new SndScreech();
        beep = new SndBeep();
        beepGo = new SndBeepGo();
        menuMusic = new SndMenuMusic();
        raceCity = new SndRaceCity();
        raceDesert = new SndRaceDesert();
        raceJungle = new SndRaceJungle();
        raceCountry = new SndRaceCountry();
        explosion = new SndExplosion();
        pickup = new SndPickup();
        boost = new SndBoost();
        rocketFire = new SndRocketFire();
        tOnLow = new flash.media.SoundTransform(0);
        tOnHigh = new flash.media.SoundTransform(0);
        tOffLow = new flash.media.SoundTransform(BASE_VOL);
        tOffHigh = new flash.media.SoundTransform(0);
        collisionCooldown = 0;
        screechCooldown = 0;
        explosionCooldown = 0;
        enginePreloadStep = 0;
    }

    // Pre-start sounds silently one per frame to avoid FP9 audio thread deadlock.
    private var enginePreloadStep:Int;
    private var raceMusicSound:flash.media.Sound;

    public function preloadEngineStep():Bool {
        var silent = new flash.media.SoundTransform(0);
        switch (enginePreloadStep) {
            case 0: chOnLow = sndOnLow.play(0, 100, silent);
            case 1: chOnHigh = sndOnHigh.play(0, 100, silent);
            case 2: chOffLow = sndOffLow.play(0, 100, silent);
            case 3: chOffHigh = sndOffHigh.play(0, 100, silent);
        }
        enginePreloadStep++;
        return enginePreloadStep >= 4;
    }

    public function startEngine():Void {
        // Just unmute — channels already playing silently
        updateEngine(0, 0);
    }

    public function stopEngine():Void {
        if (chOnLow != null) { chOnLow.stop(); chOnLow = null; }
        if (chOnHigh != null) { chOnHigh.stop(); chOnHigh = null; }
        if (chOffLow != null) { chOffLow.stop(); chOffLow = null; }
        if (chOffHigh != null) { chOffHigh.stop(); chOffHigh = null; }
    }

    // Equal-power cosine crossfade (matches original repo)
    private static function crossFade(value:Float, start:Float, end:Float):{gain1:Float, gain2:Float} {
        var x = MathUtil.clamp((value - start) / (end - start), 0, 1);
        return {
            gain1: Math.cos((1.0 - x) * 0.5 * Math.PI), // high layer
            gain2: Math.cos(x * 0.5 * Math.PI)           // low layer
        };
    }

    public function updateEngine(speedRatio:Float, throttle:Float):Void {
        // Map speed ratio (0-1) to RPM range (1000-9000) like original
        var rpm = 1000 + speedRatio * 8000;

        // RPM crossfade between low and high samples (3000-6500 range from original)
        var rpmFade = crossFade(rpm, 3000, 6500);
        var highGain = rpmFade.gain1;
        var lowGain = rpmFade.gain2;

        // Throttle crossfade between on and off samples
        var thrFade = crossFade(throttle, 0, 1);
        var onGain = thrFade.gain1;
        var offGain = thrFade.gain2;

        // Final gains = throttle blend * rpm blend * base volume
        tOnLow.volume = onGain * lowGain * BASE_VOL;
        tOnHigh.volume = onGain * highGain * BASE_VOL;
        tOffLow.volume = offGain * lowGain * BASE_VOL;
        tOffHigh.volume = offGain * highGain * BASE_VOL;

        // Self-healing: if a channel failed to start (null), retry one per frame
        if (chOnLow == null) { chOnLow = sndOnLow.play(0, 100, tOnLow); }
        else if (chOnHigh == null) { chOnHigh = sndOnHigh.play(0, 100, tOnHigh); }
        else if (chOffLow == null) { chOffLow = sndOffLow.play(0, 100, tOffLow); }
        else if (chOffHigh == null) { chOffHigh = sndOffHigh.play(0, 100, tOffHigh); }

        if (chOnLow != null) chOnLow.soundTransform = tOnLow;
        if (chOnHigh != null) chOnHigh.soundTransform = tOnHigh;
        if (chOffLow != null) chOffLow.soundTransform = tOffLow;
        if (chOffHigh != null) chOffHigh.soundTransform = tOffHigh;
    }

    public function tick(dt:Float):Void {
        if (collisionCooldown > 0) collisionCooldown -= dt;
        if (screechCooldown > 0) screechCooldown -= dt;
        if (explosionCooldown > 0) explosionCooldown -= dt;
        // Self-healing: retry race music if it failed to start
        if (raceMusicSound != null && raceMusicChannel == null) {
            raceMusicChannel = raceMusicSound.play(0, 100, new flash.media.SoundTransform(0.7));
        }
    }

    public function playCollision():Void {
        if (collisionCooldown > 0) return;
        collisionCooldown = 0.5;
        collision.play(0, 0, new flash.media.SoundTransform(0.5));
    }

    public function playScreech():Void {
        if (screechCooldown > 0) return;
        screechCooldown = 0.4;
        screech.play(0, 0, new flash.media.SoundTransform(0.3));
    }

    public function playBeep():Void {
        beep.play(0, 0, new flash.media.SoundTransform(0.6));
    }

    public function playBeepGo():Void {
        beepGo.play(0, 0, new flash.media.SoundTransform(0.6));
    }

    public function startMenuMusic():Void {
        if (menuMusicChannel == null) {
            menuMusicChannel = menuMusic.play(0, 100, new flash.media.SoundTransform(0.5));
        }
    }

    public function stopMenuMusic():Void {
        if (menuMusicChannel != null) {
            menuMusicChannel.stop();
            menuMusicChannel = null;
        }
    }

    // Store race music reference for preloading; actual play happens at startRaceMusic
    public function preloadRaceMusic(trackIndex:Int):Void {
        stopRaceMusic();
        raceMusicSound = switch (trackIndex) {
            case 0: raceCity;
            case 1: raceDesert;
            case 2: raceJungle;
            case 3: raceCountry;
            default: null;
        };
    }

    // Start race music (no preload — relies on self-healing retry in tick())
    public function startRaceMusic():Void {
        if (raceMusicSound != null) {
            raceMusicChannel = raceMusicSound.play(0, 100, new flash.media.SoundTransform(0.7));
        }
    }

    public function stopRaceMusic():Void {
        if (raceMusicChannel != null) {
            raceMusicChannel.stop();
            raceMusicChannel = null;
        }
    }

    public function playExplosion():Void {
        if (explosionCooldown > 0) return;
        explosionCooldown = 0.5;
        explosion.play(0, 0, new flash.media.SoundTransform(0.6));
    }

    public function playPickup():Void {
        pickup.play(0, 0, new flash.media.SoundTransform(0.5));
    }

    public function playBoost():Void {
        boost.play(0, 0, new flash.media.SoundTransform(0.4));
    }

    public function playRocketFire():Void {
        rocketFire.play(0, 0, new flash.media.SoundTransform(0.5));
    }
}
