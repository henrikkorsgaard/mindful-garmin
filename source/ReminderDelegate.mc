import Toybox.Lang;
import Toybox.WatchUi;

class ReminderDelegate extends WatchUi.BehaviorDelegate {

    private var _exercise as Number;

    function initialize(exercise as Number) {
        BehaviorDelegate.initialize();
        _exercise = exercise;
    }

    // Start button launches the full guided exercise, replacing the reminder
    function onSelect() as Boolean {
        var view = GarminBreatheApp.createGuidedView(_exercise);
        WatchUi.switchToView(view, new BreathingDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

    // Back button dismisses the reminder
    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        return true;
    }
}
