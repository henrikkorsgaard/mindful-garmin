import Toybox.Attention;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Graphics;
import Toybox.Timer;
import Toybox.System;

class BreathingView extends WatchUi.View {

    // Phase types for radius calculation
    private const PT_EXPAND = 0;
    private const PT_HOLD = 1;
    private const PT_CONTRACT = 2;

    // Technique types
    static const TYPE_BOX = 0;
    static const TYPE_478 = 1;
    static const TYPE_RESONANCE = 2;

    private var _title as String = "";
    private var _phaseDurations = [];
    private var _phaseLabels = [];
    private var _phaseTypes = [];
    private var _totalCycles as Number = 4;
    private var _cycleMs as Number = 0;

    private var _timer as Timer.Timer?;
    private var _startTime as Number = 0;
    private var _running as Boolean = false;
    private var _complete as Boolean = false;
    private var _vibratedStart as Boolean = false;

    function initialize(type as Number) {
        View.initialize();

        if (type == TYPE_478) {
            _title = "4-7-8 Breathing";
            _phaseDurations = [4000, 7000, 8000];
            _phaseLabels = ["Breathe in", "Hold", "Breathe out"];
            _phaseTypes = [PT_EXPAND, PT_HOLD, PT_CONTRACT];
            _totalCycles = 4;
        } else if (type == TYPE_RESONANCE) {
            _title = "Resonance";
            _phaseDurations = [5500, 5500];
            _phaseLabels = ["Breathe in", "Breathe out"];
            _phaseTypes = [PT_EXPAND, PT_CONTRACT];
            _totalCycles = 6;
        } else {
            _title = "Box Breathing";
            _phaseDurations = [4000, 4000, 4000, 4000];
            _phaseLabels = ["Breathe in", "Hold", "Breathe out", "Hold"];
            _phaseTypes = [PT_EXPAND, PT_HOLD, PT_CONTRACT, PT_HOLD];
            _totalCycles = 4;
        }

        _cycleMs = 0;
        for (var i = 0; i < _phaseDurations.size(); i++) {
            _cycleMs += _phaseDurations[i];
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
        var currentCycle = elapsed / _cycleMs;

        if (currentCycle >= _totalCycles) {
            _complete = true;
            _running = false;
            if (_timer != null) {
                _timer.stop();
            }
            WatchUi.requestUpdate();
            return;
        }

        var cycleElapsed = elapsed % _cycleMs;

        // Find current phase
        var phaseIndex = 0;
        var phaseStart = 0;
        for (var i = 0; i < _phaseDurations.size(); i++) {
            if (cycleElapsed < phaseStart + _phaseDurations[i]) {
                phaseIndex = i;
                break;
            }
            phaseStart += _phaseDurations[i];
        }

        var phaseElapsed = cycleElapsed - phaseStart;
        var phaseProgress = phaseElapsed.toFloat() / _phaseDurations[phaseIndex];
        var phaseType = _phaseTypes[phaseIndex];
        var phaseLabel = _phaseLabels[phaseIndex];

        // Calculate circle radius based on phase type
        var radius;
        if (phaseType == PT_EXPAND) {
            radius = minRadius + ((maxRadius - minRadius) * phaseProgress).toNumber();
        } else if (phaseType == PT_CONTRACT) {
            radius = maxRadius - ((maxRadius - minRadius) * phaseProgress).toNumber();
        } else {
            radius = maxRadius;
        }

        // Draw breathing circle
        dc.setColor(0x1A3A4A, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(centerX, centerY, radius);

        // Draw phase label — white text on dark circle
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY, Graphics.FONT_MEDIUM,
            phaseLabel, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Draw cycle counter
        dc.drawText(centerX, dc.getHeight() - 30, Graphics.FONT_XTINY,
            (currentCycle + 1) + "/" + _totalCycles,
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
