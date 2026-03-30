import Toybox.Attention;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;

class ReminderView extends WatchUi.View {

    private var _message as String;
    private var _exercise as Number;
    private var _vibratedStart as Boolean = false;

    function initialize(message as String, exercise as Number) {
        View.initialize();
        _message = message;
        _exercise = exercise;
    }

    function getExercise() as Number {
        return _exercise;
    }

    function onLayout(dc as Graphics.Dc) as Void {
    }

    function onShow() as Void {
        _vibratedStart = false;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        if (!_vibratedStart) {
            _vibratedStart = true;
            if (Attention has :vibrate) {
                Attention.vibrate([new Attention.VibeProfile(50, 300)]);
            }
        }

        var centerX = dc.getWidth() / 2;
        var centerY = dc.getHeight() / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY, Graphics.FONT_LARGE,
            _message, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function onHide() as Void {
    }
}
