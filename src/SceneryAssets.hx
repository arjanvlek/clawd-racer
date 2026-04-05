// Kenney's Top-Down Tanks Redux asset pack (CC0 1.0 Universal)
// Source: https://kenney.nl/assets/topdown-tanks-redux
// Mirrored at: https://github.com/StenBone/KennyTopDownTanksReduxTankGame

// -- Trees --
@:bitmap("images/scenery/tree_green_large.png")
class TreeGreenLarge extends flash.display.BitmapData {}

@:bitmap("images/scenery/tree_green_small.png")
class TreeGreenSmall extends flash.display.BitmapData {}

@:bitmap("images/scenery/tree_brown_large.png")
class TreeBrownLarge extends flash.display.BitmapData {}

@:bitmap("images/scenery/tree_brown_small.png")
class TreeBrownSmall extends flash.display.BitmapData {}

@:bitmap("images/scenery/tree_twigs.png")
class TreeTwigs extends flash.display.BitmapData {}

@:bitmap("images/scenery/leaf.png")
class Leaf extends flash.display.BitmapData {}

// -- Barrels --
@:bitmap("images/scenery/barrel_red.png")
class BarrelRed extends flash.display.BitmapData {}

@:bitmap("images/scenery/barrel_green.png")
class BarrelGreen extends flash.display.BitmapData {}

@:bitmap("images/scenery/barrel_rust.png")
class BarrelRust extends flash.display.BitmapData {}

@:bitmap("images/scenery/barrel_black.png")
class BarrelBlack extends flash.display.BitmapData {}

// -- Crates --
@:bitmap("images/scenery/crate_wood.png")
class CrateWood extends flash.display.BitmapData {}

@:bitmap("images/scenery/crate_metal.png")
class CrateMetal extends flash.display.BitmapData {}

// -- Fences --
@:bitmap("images/scenery/fence_red.png")
class FenceRed extends flash.display.BitmapData {}

@:bitmap("images/scenery/fence_yellow.png")
class FenceYellow extends flash.display.BitmapData {}

// -- Barricades --
@:bitmap("images/scenery/barricade_wood.png")
class BarricadeWood extends flash.display.BitmapData {}

@:bitmap("images/scenery/barricade_metal.png")
class BarricadeMetal extends flash.display.BitmapData {}

// -- Sandbags --
@:bitmap("images/scenery/sandbag_brown.png")
class SandbagBrown extends flash.display.BitmapData {}

@:bitmap("images/scenery/sandbag_beige.png")
class SandbagBeige extends flash.display.BitmapData {}

// -- Oil spills --
@:bitmap("images/scenery/oil_spill_large.png")
class OilSpillLarge extends flash.display.BitmapData {}

@:bitmap("images/scenery/oil_spill_small.png")
class OilSpillSmall extends flash.display.BitmapData {}

class SceneryAssets {
    // City: barrels, crates, barricades, fences
    public static var city:Array<flash.display.BitmapData>;
    // Desert: brown trees, twigs, sandbags, rust barrels, oil spills
    public static var desert:Array<flash.display.BitmapData>;
    // Jungle: green trees, leaves, wood crates, barricades
    public static var jungle:Array<flash.display.BitmapData>;
    // Country: green/brown trees, fences, wood crates, sandbags
    public static var country:Array<flash.display.BitmapData>;

    private static var initialized = false;

    public static function init():Void {
        if (initialized) return;
        initialized = true;

        city = [
            new BarrelRed(0, 0),
            new BarrelBlack(0, 0),
            new BarrelGreen(0, 0),
            new CrateMetal(0, 0),
            new CrateWood(0, 0),
            new BarricadeMetal(0, 0),
            new FenceRed(0, 0),
            new FenceYellow(0, 0),
            new OilSpillLarge(0, 0),
            new OilSpillSmall(0, 0)
        ];

        desert = [
            new TreeBrownLarge(0, 0),
            new TreeBrownSmall(0, 0),
            new TreeTwigs(0, 0),
            new TreeTwigs(0, 0),
            new BarrelRust(0, 0),
            new BarrelRust(0, 0),
            new SandbagBrown(0, 0),
            new SandbagBeige(0, 0),
            new OilSpillSmall(0, 0),
            new OilSpillLarge(0, 0)
        ];

        jungle = [
            new TreeGreenLarge(0, 0),
            new TreeGreenLarge(0, 0),
            new TreeGreenSmall(0, 0),
            new TreeGreenSmall(0, 0),
            new Leaf(0, 0),
            new Leaf(0, 0),
            new CrateWood(0, 0),
            new BarricadeWood(0, 0),
            new TreeBrownLarge(0, 0),
            new TreeBrownSmall(0, 0)
        ];

        country = [
            new TreeGreenLarge(0, 0),
            new TreeGreenSmall(0, 0),
            new TreeBrownSmall(0, 0),
            new FenceYellow(0, 0),
            new FenceRed(0, 0),
            new CrateWood(0, 0),
            new SandbagBeige(0, 0),
            new BarrelGreen(0, 0),
            new BarrelRust(0, 0),
            new TreeTwigs(0, 0)
        ];
    }

    public static function getForTheme(theme:String):Array<flash.display.BitmapData> {
        init();
        return switch (theme) {
            case "city": city;
            case "desert": desert;
            case "jungle": jungle;
            case "country": country;
            default: city;
        };
    }
}
