import Toybox.Application;
import Toybox.Application.Storage;
import Toybox.Attention;
import Toybox.Background;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

(:background)
class GarminBreatheApp extends Application.AppBase {

    private static const ANCHOR_WORDS = ["Safe", "Slow", "Here", "Feel"];

    private static const TECH_KEYS = [
        "tech_box", "tech_478", "tech_resonance",
        "tech_stop", "tech_bodyscan", "tech_senses",
        "tech_anchor"
    ];

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        scheduleNextReminder();
    }

    function onStop(state as Dictionary?) as Void {
    }

    // Manual open: show main menu
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [createMainMenu(), new MainMenuDelegate()];
    }

    // Background wake: vibrate + push random technique
    function onBackgroundData(data) as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(100, 500)]);
        }
        WatchUi.pushView(createRandomView(), new BreathingDelegate(), WatchUi.SLIDE_UP);
        scheduleNextReminder();
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new BackgroundServiceDelegate()];
    }

    // --- Menu creation ---

    static function createMainMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => "Breathe"});
        menu.addItem(new WatchUi.MenuItem("Start Exercise", "Random", "start", null));
        menu.addItem(new WatchUi.MenuItem("Try Exercise", null, "try", null));
        menu.addItem(new WatchUi.MenuItem("Settings", null, "settings", null));
        return menu;
    }

    static function createTryMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => "Try Exercise"});
        menu.addItem(new WatchUi.MenuItem("Box Breathing", "4-4-4-4", "box", null));
        menu.addItem(new WatchUi.MenuItem("4-7-8 Breathing", null, "478", null));
        menu.addItem(new WatchUi.MenuItem("Resonance", "5.5s / 5.5s", "resonance", null));
        menu.addItem(new WatchUi.MenuItem("STOP", null, "stop", null));
        menu.addItem(new WatchUi.MenuItem("Body Scan", null, "bodyscan", null));
        menu.addItem(new WatchUi.MenuItem("Grounding", "3-2-1 Senses", "senses", null));
        menu.addItem(new WatchUi.MenuItem("Anchor: Safe", null, "anchor_safe", null));
        menu.addItem(new WatchUi.MenuItem("Anchor: Slow", null, "anchor_slow", null));
        menu.addItem(new WatchUi.MenuItem("Anchor: Here", null, "anchor_here", null));
        menu.addItem(new WatchUi.MenuItem("Anchor: Feel", null, "anchor_feel", null));
        return menu;
    }

    static function createSettingsMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => "Settings"});

        var startH = getNum("startHour", 7);
        var endH = getNum("endHour", 20);
        var freq = getNum("freqMin", 60);

        menu.addItem(new WatchUi.MenuItem("Start Hour", startH.toString() + ":00", "startHour", null));
        menu.addItem(new WatchUi.MenuItem("End Hour", endH.toString() + ":00", "endHour", null));
        menu.addItem(new WatchUi.MenuItem("Frequency", freq.toString() + " min", "freqMin", null));

        // Technique toggles
        menu.addItem(new WatchUi.ToggleMenuItem("Box Breathing", {:enabled => "On", :disabled => "Off"}, "tech_box", getBool("tech_box", true), null));
        menu.addItem(new WatchUi.ToggleMenuItem("4-7-8 Breathing", {:enabled => "On", :disabled => "Off"}, "tech_478", getBool("tech_478", true), null));
        menu.addItem(new WatchUi.ToggleMenuItem("Resonance", {:enabled => "On", :disabled => "Off"}, "tech_resonance", getBool("tech_resonance", true), null));
        menu.addItem(new WatchUi.ToggleMenuItem("STOP", {:enabled => "On", :disabled => "Off"}, "tech_stop", getBool("tech_stop", true), null));
        menu.addItem(new WatchUi.ToggleMenuItem("Body Scan", {:enabled => "On", :disabled => "Off"}, "tech_bodyscan", getBool("tech_bodyscan", true), null));
        menu.addItem(new WatchUi.ToggleMenuItem("Grounding", {:enabled => "On", :disabled => "Off"}, "tech_senses", getBool("tech_senses", true), null));
        menu.addItem(new WatchUi.ToggleMenuItem("Anchor Word", {:enabled => "On", :disabled => "Off"}, "tech_anchor", getBool("tech_anchor", true), null));

        return menu;
    }

    static function createHourMenu(title as String) as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => title});
        for (var h = 5; h <= 23; h++) {
            menu.addItem(new WatchUi.MenuItem(h.toString() + ":00", null, h, null));
        }
        return menu;
    }

    static function createFrequencyMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => "Frequency"});
        menu.addItem(new WatchUi.MenuItem("30 min", null, 30, null));
        menu.addItem(new WatchUi.MenuItem("60 min", null, 60, null));
        menu.addItem(new WatchUi.MenuItem("90 min", null, 90, null));
        menu.addItem(new WatchUi.MenuItem("120 min", null, 120, null));
        menu.addItem(new WatchUi.MenuItem("180 min", null, 180, null));
        return menu;
    }

    // --- Technique view creation ---

    static function createRandomView() as WatchUi.View {
        // Build list of enabled technique indices
        var enabled = [];
        for (var i = 0; i < TECH_KEYS.size(); i++) {
            if (getBool(TECH_KEYS[i], true)) {
                enabled.add(i);
            }
        }
        if (enabled.size() == 0) {
            return new BreathingView(BreathingView.TYPE_BOX);
        }
        var pick = enabled[Math.rand() % enabled.size()] as Number;
        return createTechniqueView(pick);
    }

    static function createTechniqueView(id as Number) as WatchUi.View {
        if (id == 0) { return new BreathingView(BreathingView.TYPE_BOX); }
        if (id == 1) { return new BreathingView(BreathingView.TYPE_478); }
        if (id == 2) { return new BreathingView(BreathingView.TYPE_RESONANCE); }
        if (id == 3) { return new GuidedView(GuidedView.TYPE_STOP); }
        if (id == 4) { return new GuidedView(GuidedView.TYPE_BODY_SCAN); }
        if (id == 5) { return new GuidedView(GuidedView.TYPE_SENSES); }
        // Anchor with random word
        return new AnchorView(ANCHOR_WORDS[Math.rand() % ANCHOR_WORDS.size()]);
    }

    // --- Scheduling ---

    static function scheduleNextReminder() as Void {
        var startHour = getNum("startHour", 7);
        var endHour = getNum("endHour", 20);
        var freqMin = getNum("freqMin", 60);

        // Add jitter: ±25% of frequency
        var jitterRange = freqMin / 4;
        if (jitterRange < 5) { jitterRange = 5; }
        var jitter = (Math.rand() % (jitterRange * 2 + 1)) - jitterRange;
        var intervalMin = freqMin + jitter;
        if (intervalMin < 5) { intervalMin = 5; }

        var now = Time.now();
        var nextTime = now.add(new Time.Duration(intervalMin * 60));

        // Check if next time falls within active hours
        var info = Gregorian.info(nextTime, Time.FORMAT_SHORT);
        if (info.hour >= endHour || info.hour < startHour) {
            // Jump to startHour with random minute
            var todayInfo = Gregorian.info(now, Time.FORMAT_SHORT);
            nextTime = Gregorian.moment({
                :year => todayInfo.year,
                :month => todayInfo.month,
                :day => todayInfo.day,
                :hour => startHour,
                :minute => Math.rand() % 55 + 5,
                :second => 0
            });
            // If that's in the past, add a day
            if (nextTime.compare(now) <= 0) {
                nextTime = nextTime.add(new Time.Duration(86400));
            }
        }

        try {
            Background.registerForTemporalEvent(nextTime);
        } catch (e) {
            System.println("Failed to register temporal event: " + e.getErrorMessage());
        }
    }

    // --- Storage helpers ---

    static function getNum(key as String, defaultVal as Number) as Number {
        var val = Storage.getValue(key);
        if (val == null) { return defaultVal; }
        return val as Number;
    }

    static function getBool(key as String, defaultVal as Boolean) as Boolean {
        var val = Storage.getValue(key);
        if (val == null) { return defaultVal; }
        return val as Boolean;
    }
}
