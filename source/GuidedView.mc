import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Timer;
import Toybox.System;
import Toybox.Attention;

class GuidedView extends WatchUi.View {

    static const TYPE_STOP = 0;
    static const TYPE_BODY_SCAN = 1;
    static const TYPE_SENSES = 2;
    static const TYPE_STRETCH = 3;
    static const TYPE_ORIENT = 4;

    private var _title as String = "";
    private var _steps = [];
    private var _stepDurations = [];

    private var _timer as Timer.Timer?;
    private var _startTime as Number = 0;
    private var _totalMs as Number = 0;
    private var _running as Boolean = false;
    private var _complete as Boolean = false;
    private var _vibratedStart as Boolean = false;

    function initialize(type as Number) {
        View.initialize();

        if (type == TYPE_BODY_SCAN) {
            _title = "Body Scan";
            _steps = [
                "Notice your feet",
                "Notice your hands",
                "Notice your\nshoulders",
                "Notice your jaw",
                "Notice your\nbreath"
            ];
            _stepDurations = [15000, 15000, 15000, 15000, 15000];
        } else if (type == TYPE_SENSES) {
            _title = "Grounding";
            _steps = [
                "Notice 3 things\nyou can see",
                "Notice 2 things\nyou can hear",
                "Notice 1 thing\nyou can feel"
            ];
            _stepDurations = [20000, 20000, 20000];
        } else if (type == TYPE_STRETCH) {
            _title = "Stretch";
            _steps = [
                "Tilt head to\nleft shoulder.\nHold",
                "Now tilt right.\nHold",
                "Roll shoulders:\nup, back, down",
                "Squeeze shoulder\nblades back.\nHold",
                "Open chest:\narms wide,\npalms up"
            ];
            _stepDurations = [12000, 12000, 15000, 15000, 12000];
        } else if (type == TYPE_ORIENT) {
            _title = "Orient";
            _steps = [
                "Pause.\nSoften your gaze",
                "Slowly look\naround. Notice\n3 things",
                "Pick one thing.\nNotice its color",
                "Notice the\nfarthest thing\nyou can see",
                "Slow breath.\nFeel your feet",
                "Notice how\nyou feel now"
            ];
            _stepDurations = [15000, 15000, 15000, 15000, 15000, 15000];
        } else {
            _title = "STOP";
            _steps = [
                "Stop\nwhat you're doing",
                "Take\none deep breath",
                "Observe\nhow you feel",
                "Proceed\nwith awareness"
            ];
            _stepDurations = [10000, 15000, 15000, 10000];
        }

        _totalMs = 0;
        for (var i = 0; i < _stepDurations.size(); i++) {
            _totalMs += _stepDurations[i];
        }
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

        // Title at top
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, 25, Graphics.FONT_XTINY,
            _title, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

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

        // Find current step
        var stepIndex = 0;
        var stepStart = 0;
        for (var i = 0; i < _stepDurations.size(); i++) {
            if (elapsed < stepStart + _stepDurations[i]) {
                stepIndex = i;
                break;
            }
            stepStart += _stepDurations[i];
            if (i == _stepDurations.size() - 1) {
                // Past the last step
                _complete = true;
                _running = false;
                if (_timer != null) {
                    _timer.stop();
                }
                // End vibration
                if (Attention has :vibrate) {
                    Attention.vibrate([new Attention.VibeProfile(50, 300)]);
                }
                WatchUi.requestUpdate();
                return;
            }
        }

        // Vibrate on step transitions (check if we just crossed a boundary)
        var stepElapsed = elapsed - stepStart;
        if (stepIndex > 0 && stepElapsed < 150) {
            if (Attention has :vibrate) {
                Attention.vibrate([new Attention.VibeProfile(50, 200)]);
            }
        }

        // Draw step text
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY, Graphics.FONT_LARGE,
            _steps[stepIndex], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Draw step counter
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, dc.getHeight() - 30, Graphics.FONT_XTINY,
            (stepIndex + 1) + "/" + _steps.size(),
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
