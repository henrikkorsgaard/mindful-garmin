import Toybox.Lang;
import Toybox.WatchUi;

class MainMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as String;

        if (id.equals("start")) {
            WatchUi.pushView(GarminBreatheApp.createRandomView(),
                new BreathingDelegate(), WatchUi.SLIDE_UP);
        } else if (id.equals("try")) {
            WatchUi.pushView(GarminBreatheApp.createTryMenu(),
                new TryMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id.equals("settings")) {
            WatchUi.pushView(GarminBreatheApp.createSettingsMenu(),
                new SettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
        }
    }
}
