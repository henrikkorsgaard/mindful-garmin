import Toybox.Background;
import Toybox.Lang;
import Toybox.System;

(:background)
class BackgroundServiceDelegate extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        Background.requestApplicationWake("Time to breathe");
        Background.exit(true);
    }
}
