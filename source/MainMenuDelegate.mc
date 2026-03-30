import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

class MainMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as String;

        if (id.equals("start")) {
            var pick = Math.rand() % GarminBreatheApp.NUM_EXERCISES;
            var guided = GarminBreatheApp.getBool("guided", true);
            if (guided) {
                WatchUi.pushView(GarminBreatheApp.createGuidedView(pick),
                    new BreathingDelegate(), WatchUi.SLIDE_UP);
            } else {
                WatchUi.pushView(
                    new ReminderView(GarminBreatheApp.REMINDER_MESSAGES[pick], pick),
                    new ReminderDelegate(pick), WatchUi.SLIDE_UP);
            }
        } else if (id.equals("try")) {
            WatchUi.pushView(GarminBreatheApp.createTryMenu(),
                new TryMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id.equals("settings")) {
            WatchUi.pushView(GarminBreatheApp.createSettingsMenu(),
                new SettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
        }
    }
}
