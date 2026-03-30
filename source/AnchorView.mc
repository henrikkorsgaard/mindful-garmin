import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Timer;
import Toybox.System;
import Toybox.Attention;

class AnchorView extends WatchUi.View {

    private const DURATION_MS = 60000;

    private var _word as String;
    private var _timer as Timer.Timer?;
    private var _startTime as Number = 0;
    private var _running as Boolean = false;
    private var _complete as Boolean = false;
    private var _vibratedStart as Boolean = false;

    function initialize(word as String) {
        View.initialize();
        _word = word;
    }

    function onLayout(dc as Graphics.Dc) as Void {
    }

    function onShow() as Void {
        _startTime = System.getTimer();
        _running = true;
        _complete = false;
        _vibratedStart = false;
        _timer = new Timer.Timer();
        _timer.start(method(:onTimer), 100, true);
    }

    function onTimer() as Void {
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var centerX = dc.getWidth() / 2;
        var centerY = dc.getHeight() / 2;

        if (_complete) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, centerY, Graphics.FONT_MEDIUM,
                "Done", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        if (!_running) {
            return;
        }

        // Opening vibration
        if (!_vibratedStart) {
            _vibratedStart = true;
            if (Attention has :vibrate) {
                Attention.vibrate([new Attention.VibeProfile(50, 300)]);
            }
        }

        var elapsed = System.getTimer() - _startTime;

        if (elapsed >= DURATION_MS) {
            _complete = true;
            _running = false;
            if (_timer != null) {
                _timer.stop();
            }
            // Closing vibration
            if (Attention has :vibrate) {
                Attention.vibrate([new Attention.VibeProfile(50, 300)]);
            }
            WatchUi.requestUpdate();
            return;
        }

        // Title
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, 25, Graphics.FONT_XTINY,
            "Anchor", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Anchor word — large and centered
        dc.setColor(0x4488AA, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY, Graphics.FONT_LARGE,
            _word, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Time remaining
        var remaining = (DURATION_MS - elapsed) / 1000;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, dc.getHeight() - 30, Graphics.FONT_XTINY,
            remaining + "s",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function onHide() as Void {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
        _running = false;
    }
}
