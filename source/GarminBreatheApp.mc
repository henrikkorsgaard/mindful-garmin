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

    // The 5 exercises
    static const EX_BREATHE = 0;
    static const EX_OBSERVE = 1;
    static const EX_FEEL = 2;
    static const EX_STRETCH = 3;
    static const NUM_EXERCISES = 4;

    private static const ANCHOR_WORDS = ["Safe", "Slow", "Here", "Feel"];

    static const REMINDER_MESSAGES = [
        "Slow down\nand breathe",
        "Slow down\nand observe",
        "Slow down\nand feel",
        "Slow down\nand stretch"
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

    // Background wake: vibrate + show exercise based on mode
    function onBackgroundData(data) as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(100, 500)]);
        }
        var pick = Math.rand() % NUM_EXERCISES;
        var guided = getBool("guided", true);
        if (guided) {
            WatchUi.switchToView(createGuidedView(pick), new BreathingDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else {
            WatchUi.switchToView(new ReminderView(REMINDER_MESSAGES[pick], pick), new ReminderDelegate(pick), WatchUi.SLIDE_IMMEDIATE);
        }
        scheduleNextReminder();
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new BackgroundServiceDelegate()];
    }

    // --- Menu creation ---

    static function createMainMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => "Mindful"});
        menu.addItem(new WatchUi.MenuItem("Start Exercise", "Random", "start", null));
        menu.addItem(new WatchUi.MenuItem("Try Exercise", null, "try", null));
        menu.addItem(new WatchUi.MenuItem("Settings", null, "settings", null));
        return menu;
    }

    static function createTryMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => "Try Exercise"});
        menu.addItem(new WatchUi.MenuItem("Breathe", null, "breathe", null));
        menu.addItem(new WatchUi.MenuItem("Observe", null, "observe", null));
        menu.addItem(new WatchUi.MenuItem("Feel", null, "feel", null));
        menu.addItem(new WatchUi.MenuItem("Stretch", null, "stretch", null));
        return menu;
    }

    static function createSettingsMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({:title => "Settings"});

        var startH = getNum("startHour", 7);
        var endH = getNum("endHour", 20);
        var freq = getNum("freqMin", 60);
        var guided = getBool("guided", true);

        menu.addItem(new WatchUi.ToggleMenuItem(
            "Mode",
            {:enabled => "Guided", :disabled => "Reminder"},
            "guided", guided, null));
        menu.addItem(new WatchUi.MenuItem("Start Hour", startH.toString() + ":00", "startHour", null));
        menu.addItem(new WatchUi.MenuItem("End Hour", endH.toString() + ":00", "endHour", null));
        menu.addItem(new WatchUi.MenuItem("Frequency", freq.toString() + " min", "freqMin", null));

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

    // --- Exercise view creation ---

    static function createGuidedView(exercise as Number) as WatchUi.View {
        if (exercise == EX_BREATHE) {
            return new BreathingView(BreathingView.TYPE_RESONANCE);
        } else if (exercise == EX_OBSERVE) {
            return new GuidedView(GuidedView.TYPE_SENSES);
        } else if (exercise == EX_STRETCH) {
            return new GuidedView(GuidedView.TYPE_STRETCH);
        } else {
            return new AnchorView(ANCHOR_WORDS[Math.rand() % ANCHOR_WORDS.size()]);
        }
    }

    // --- Scheduling ---

    static function scheduleNextReminder() as Void {
        var startHour = getNum("startHour", 7);
        var endHour = getNum("endHour", 20);
        var freqMin = getNum("freqMin", 60);

        // Add jitter: +/-25% of frequency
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
            var todayInfo = Gregorian.info(now, Time.FORMAT_SHORT);
            nextTime = Gregorian.moment({
                :year => todayInfo.year,
                :month => todayInfo.month,
                :day => todayInfo.day,
                :hour => startHour,
                :minute => Math.rand() % 55 + 5,
                :second => 0
            });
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
