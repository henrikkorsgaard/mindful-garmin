import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Timer;
import Toybox.System;

class BreathingView extends WatchUi.View {

    // Breathing phases
    enum {
        PHASE_INHALE,
        PHASE_HOLD,
        PHASE_EXHALE
    }

    // Duration of each phase in milliseconds
    private const INHALE_MS = 4000;
    private const HOLD_MS = 4000;
    private const EXHALE_MS = 4000;
    private const CYCLE_MS = INHALE_MS + HOLD_MS + EXHALE_MS;
    private const TOTAL_CYCLES = 5;

    private var _timer as Timer.Timer?;
    private var _startTime as Number = 0;
    private var _running as Boolean = false;
    private var _complete as Boolean = false;

    function initialize() {
        View.initialize();
    }

    function onLayout(dc as Graphics.Dc) as Void {
    }

    function onShow() as Void {
        _startTime = System.getTimer();
        _running = true;
        _complete = false;
        _timer = new Timer.Timer();
        _timer.start(method(:onTimer), 50, true);
    }

    function onTimer() as Void {
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var centerX = dc.getWidth() / 2;
        var centerY = dc.getHeight() / 2;
        var maxRadius = dc.getWidth() / 3;
        var minRadius = dc.getWidth() / 8;

        if (_complete) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, centerY, Graphics.FONT_MEDIUM,
                "Done", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        if (!_running) {
            return;
        }

        var elapsed = System.getTimer() - _startTime;
        var currentCycle = elapsed / CYCLE_MS;

        if (currentCycle >= TOTAL_CYCLES) {
            _complete = true;
            _running = false;
            if (_timer != null) {
                _timer.stop();
            }
            WatchUi.requestUpdate();
            return;
        }

        var cycleElapsed = elapsed % CYCLE_MS;
        var phase;
        var phaseProgress;
        var phaseLabel;

        if (cycleElapsed < INHALE_MS) {
            phase = PHASE_INHALE;
            phaseProgress = cycleElapsed.toFloat() / INHALE_MS;
            phaseLabel = "Breathe in";
        } else if (cycleElapsed < INHALE_MS + HOLD_MS) {
            phase = PHASE_HOLD;
            phaseProgress = (cycleElapsed - INHALE_MS).toFloat() / HOLD_MS;
            phaseLabel = "Hold";
        } else {
            phase = PHASE_EXHALE;
            phaseProgress = (cycleElapsed - INHALE_MS - HOLD_MS).toFloat() / EXHALE_MS;
            phaseLabel = "Breathe out";
        }

        // Calculate circle radius based on phase
        var radius;
        if (phase == PHASE_INHALE) {
            radius = minRadius + ((maxRadius - minRadius) * phaseProgress).toNumber();
        } else if (phase == PHASE_HOLD) {
            radius = maxRadius;
        } else {
            radius = maxRadius - ((maxRadius - minRadius) * phaseProgress).toNumber();
        }

        // Draw breathing circle
        dc.setColor(0x4488AA, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(centerX, centerY, radius);

        // Draw phase label
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY, Graphics.FONT_SMALL,
            phaseLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Draw cycle counter
        dc.drawText(centerX, dc.getHeight() - 30, Graphics.FONT_XTINY,
            (currentCycle + 1) + "/" + TOTAL_CYCLES,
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
