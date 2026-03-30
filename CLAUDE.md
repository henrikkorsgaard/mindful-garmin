# Garmin Breathe

Connect IQ app for Fenix 7 Sapphire Solar. Periodic mindfulness nudges with a ~2 minute guided breathing exercise.

## Build

Requires Garmin Connect IQ SDK. Install standalone SDK Manager from https://developer.garmin.com/connect-iq/sdk/ (needs Java 11+).

```sh
# Compile (developer key lives in ~/.ssh/)
monkeyc -d fenix7 -f monkey.jungle -o build/app.prg -y ~/.ssh/developer_key.der

# Run in simulator
connectiq
monkeydo build/app.prg fenix7
```

## Project Structure

```
source/
  GarminBreatheApp.mc       # App entry point, background wake handling
  BreathingView.mc          # Breathing animation (expand/contract circle)
  BreathingDelegate.mc      # Input handling (back button)
  BackgroundServiceDelegate.mc  # Random reminder scheduling (30-90 min)
resources/
  drawables/drawables.xml   # Launcher icon reference
  strings/strings.xml       # App name
manifest.xml                # Connect IQ manifest (fenix7, Background permission)
monkey.jungle               # Build manifest
```

## Target Device

- Fenix 7 Sapphire Solar (device ID: `fenix7`)
- Round MIP display, Connect IQ API 4.2.x
- No AMOLED concerns

## Language

Monkey C. Garmin's proprietary language with JavaScript-like syntax and static typing.

## Key Constraints

- Background temporal events: 5-minute minimum interval (Garmin hard limit). We use 30-90 min.
- Haptic vibration: max 8 segments per `vibrate()` call.
- Developer key lives at `~/.ssh/developer_key.der` (with `.pem` alongside). Do not commit these.
- Need a `launcher_icon.png` (40x40) in `resources/drawables/` before first build.

## Planning

Experiment brief and research notes in memex: `experiments/garmin-breathe/`
