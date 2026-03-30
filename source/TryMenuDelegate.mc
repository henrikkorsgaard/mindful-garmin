import Toybox.Lang;
import Toybox.WatchUi;

class TryMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as String;
        var exercise = -1;

        if (id.equals("breathe")) {
            exercise = GarminBreatheApp.EX_BREATHE;
        } else if (id.equals("observe")) {
            exercise = GarminBreatheApp.EX_OBSERVE;
        } else if (id.equals("feel")) {
            exercise = GarminBreatheApp.EX_FEEL;
        } else if (id.equals("stretch")) {
            exercise = GarminBreatheApp.EX_STRETCH;
        }

        if (exercise >= 0) {
            var guided = GarminBreatheApp.getBool("guided", true);
            if (guided) {
                WatchUi.pushView(GarminBreatheApp.createGuidedView(exercise),
                    new BreathingDelegate(), WatchUi.SLIDE_UP);
            } else {
                WatchUi.pushView(
                    new ReminderView(GarminBreatheApp.REMINDER_MESSAGES[exercise], exercise),
                    new ReminderDelegate(exercise), WatchUi.SLIDE_UP);
            }
        }
    }
}
