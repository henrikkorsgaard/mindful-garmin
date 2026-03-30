import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();

        if (id instanceof String) {
            var idStr = id as String;
            if (idStr.equals("startHour")) {
                WatchUi.pushView(GarminBreatheApp.createHourMenu("Start Hour"),
                    new HourSelectDelegate("startHour"), WatchUi.SLIDE_LEFT);
            } else if (idStr.equals("endHour")) {
                WatchUi.pushView(GarminBreatheApp.createHourMenu("End Hour"),
                    new HourSelectDelegate("endHour"), WatchUi.SLIDE_LEFT);
            } else if (idStr.equals("freqMin")) {
                WatchUi.pushView(GarminBreatheApp.createFrequencyMenu(),
                    new FrequencySelectDelegate(), WatchUi.SLIDE_LEFT);
            }
        }

        // Handle technique toggles
        if (item instanceof WatchUi.ToggleMenuItem) {
            var toggle = item as WatchUi.ToggleMenuItem;
            Storage.setValue(toggle.getId() as String, toggle.isEnabled());
        }
    }
}

class HourSelectDelegate extends WatchUi.Menu2InputDelegate {

    private var _key as String;

    function initialize(key as String) {
        Menu2InputDelegate.initialize();
        _key = key;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var hour = item.getId() as Number;
        Storage.setValue(_key, hour);
        // Reschedule with new hours
        GarminBreatheApp.scheduleNextReminder();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class FrequencySelectDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var minutes = item.getId() as Number;
        Storage.setValue("freqMin", minutes);
        // Reschedule with new frequency
        GarminBreatheApp.scheduleNextReminder();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
