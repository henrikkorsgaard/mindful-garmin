import Toybox.Background;
import Toybox.System;
import Toybox.Time;
import Toybox.Math;

(:background)
class BackgroundServiceDelegate extends System.ServiceDelegate {

    // Reminder interval range in minutes
    private const MIN_INTERVAL_MIN = 30;
    private const MAX_INTERVAL_MIN = 90;

    function initialize() {
        ServiceDelegate.initialize();
    }

    // Called when a temporal event fires
    function onTemporalEvent() as Void {
        // Schedule the next reminder
        scheduleNextReminder();

        // Wake the app
        Background.requestApplicationWake("Time to breathe");
        Background.exit(true);
    }

    // Schedule a temporal event at a random future time
    static function scheduleNextReminder() as Void {
        var intervalMin = MIN_INTERVAL_MIN +
            Math.rand() % (MAX_INTERVAL_MIN - MIN_INTERVAL_MIN);
        var intervalSec = intervalMin * 60;
        var nextTime = Time.now().add(new Time.Duration(intervalSec));

        try {
            Background.registerForTemporalEvent(nextTime);
        } catch (e) {
            System.println("Failed to register temporal event: " + e.getErrorMessage());
        }
    }
}
