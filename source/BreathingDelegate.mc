import Toybox.Lang;
import Toybox.WatchUi;

class BreathingDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }

    // Long-press UP / menu button opens the main menu
    function onMenu() as Boolean {
        WatchUi.pushView(GarminBreatheApp.createMainMenu(),
            new MainMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }
}
