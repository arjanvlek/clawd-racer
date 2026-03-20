class TrackData {
    public static function get(index:Int):TrackDef {
        return switch (index) {
            case 0: city();
            case 1: desert();
            case 2: jungle();
            case 3: country();
            default: city();
        };
    }

    public static function city():TrackDef {
        return {
            name: "City Circuit",
            waypoints: [
                // Start on the top straight (was index 1)
                {x: 700, y: 200}, {x: 1000, y: 200},
                {x: 1200, y: 200}, {x: 1400, y: 300}, {x: 1400, y: 500},
                {x: 1400, y: 700}, {x: 1400, y: 900}, {x: 1300, y: 1050},
                {x: 1100, y: 1100}, {x: 900, y: 1100}, {x: 700, y: 1100},
                {x: 500, y: 1050}, {x: 400, y: 900}, {x: 400, y: 700},
                {x: 500, y: 550}, {x: 650, y: 500}, {x: 650, y: 400},
                {x: 500, y: 350}, {x: 300, y: 350},
                {x: 300, y: 200}
            ],
            halfWidth: 35,
            worldW: 2000,
            worldH: 1500,
            checkpoints: [0, 4, 8, 12, 16],
            theme: "city"
        };
    }

    public static function desert():TrackDef {
        return {
            name: "Desert Dash",
            waypoints: [
                // Start on the top straight (was index 1)
                {x: 800, y: 250}, {x: 1200, y: 280},
                {x: 1600, y: 350}, {x: 2000, y: 500}, {x: 2200, y: 750},
                {x: 2400, y: 1000}, {x: 2300, y: 1300}, {x: 2000, y: 1500},
                {x: 1600, y: 1600}, {x: 1200, y: 1550}, {x: 800, y: 1400},
                {x: 500, y: 1200}, {x: 300, y: 900}, {x: 250, y: 600},
                {x: 300, y: 400}, {x: 400, y: 300}
            ],
            halfWidth: 40,
            worldW: 2800,
            worldH: 1900,
            checkpoints: [0, 3, 7, 11],
            theme: "desert"
        };
    }

    public static function jungle():TrackDef {
        return {
            name: "Jungle Run",
            waypoints: [
                // Start on the horizontal straight (was index 14)
                {x: 900, y: 200}, {x: 1050, y: 200}, {x: 1150, y: 300}, {x: 1150, y: 450},
                {x: 1100, y: 600}, {x: 1000, y: 720}, {x: 850, y: 800},
                {x: 700, y: 850}, {x: 550, y: 900}, {x: 400, y: 950},
                {x: 300, y: 1000}, {x: 200, y: 900}, {x: 180, y: 750},
                {x: 200, y: 600}, {x: 220, y: 450}, {x: 260, y: 350},
                {x: 300, y: 300}, {x: 400, y: 250}, {x: 550, y: 220},
                {x: 700, y: 250}, {x: 800, y: 350}, {x: 850, y: 480},
                {x: 780, y: 580}, {x: 650, y: 620}, {x: 520, y: 580},
                {x: 450, y: 500}, {x: 420, y: 400}, {x: 480, y: 320},
                {x: 600, y: 300}, {x: 750, y: 280}
            ],
            halfWidth: 27,
            worldW: 1500,
            worldH: 1500,
            checkpoints: [0, 6, 12, 18, 24],
            theme: "jungle"
        };
    }

    public static function country():TrackDef {
        return {
            name: "Country Road",
            waypoints: [
                // Start on the gentle straight (was index 1)
                {x: 600, y: 300}, {x: 850, y: 280},
                {x: 1100, y: 320}, {x: 1350, y: 400}, {x: 1550, y: 550},
                {x: 1700, y: 750}, {x: 1750, y: 1000}, {x: 1650, y: 1200},
                {x: 1450, y: 1350}, {x: 1200, y: 1400}, {x: 950, y: 1380},
                {x: 700, y: 1300}, {x: 500, y: 1150}, {x: 350, y: 950},
                {x: 280, y: 700}, {x: 300, y: 500}, {x: 350, y: 400},
                {x: 400, y: 350}
            ],
            halfWidth: 32,
            worldW: 2500,
            worldH: 2000,
            checkpoints: [0, 3, 8, 12],
            theme: "country"
        };
    }
}
