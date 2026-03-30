import Toybox.Lang;
import Toybox.WatchUi;

class TryMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as String;
        var view = null;

        if (id.equals("breathe")) {
            view = GarminBreatheApp.createExerciseView(GarminBreatheApp.EX_BREATHE);
        } else if (id.equals("observe")) {
            view = GarminBreatheApp.createExerciseView(GarminBreatheApp.EX_OBSERVE);
        } else if (id.equals("feel")) {
            view = GarminBreatheApp.createExerciseView(GarminBreatheApp.EX_FEEL);
        }

        if (view != null) {
            WatchUi.pushView(view, new BreathingDelegate(), WatchUi.SLIDE_UP);
        }
    }
}
