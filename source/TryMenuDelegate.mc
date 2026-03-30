import Toybox.Lang;
import Toybox.WatchUi;

class TryMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as String;
        var view = null;

        if (id.equals("box")) {
            view = new BreathingView(BreathingView.TYPE_BOX);
        } else if (id.equals("478")) {
            view = new BreathingView(BreathingView.TYPE_478);
        } else if (id.equals("resonance")) {
            view = new BreathingView(BreathingView.TYPE_RESONANCE);
        } else if (id.equals("stop")) {
            view = new GuidedView(GuidedView.TYPE_STOP);
        } else if (id.equals("bodyscan")) {
            view = new GuidedView(GuidedView.TYPE_BODY_SCAN);
        } else if (id.equals("senses")) {
            view = new GuidedView(GuidedView.TYPE_SENSES);
        } else if (id.equals("anchor_safe")) {
            view = new AnchorView("Safe");
        } else if (id.equals("anchor_slow")) {
            view = new AnchorView("Slow");
        } else if (id.equals("anchor_here")) {
            view = new AnchorView("Here");
        } else if (id.equals("anchor_feel")) {
            view = new AnchorView("Feel");
        }

        if (view != null) {
            WatchUi.pushView(view, new BreathingDelegate(), WatchUi.SLIDE_UP);
        }
    }
}
