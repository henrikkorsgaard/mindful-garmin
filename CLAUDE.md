# Mindful Garmin

Connect IQ app for Fenix 7 Sapphire Solar. Periodic mindfulness nudges with guided breathing, grounding, and anchor word exercises.

## Build

Requires Garmin Connect IQ SDK. Install standalone SDK Manager from https://developer.garmin.com/connect-iq/sdk/ (needs Java 11+).

```sh
# Compile (developer key lives in ~/.ssh/)
monkeyc -d fenix7 -f monkey.jungle -o build/app.prg -y ~/.ssh/developer_key.der

# Run in simulator
connectiq &
sleep 3
monkeydo build/app.prg fenix7
```

## Project Structure

```
source/
  GarminBreatheApp.mc         # App entry, menus, scheduling, random exercise selection
  BreathingView.mc            # Breathing animation (expand/contract circle)
  GuidedView.mc               # Step-through text exercises (senses grounding)
  AnchorView.mc               # Anchor word display (Safe/Slow/Here/Feel)
  ReminderView.mc             # Simple reminder text, dismiss on button press
  BreathingDelegate.mc        # Input handling (back button, menu button)
  MainMenuDelegate.mc         # Main menu handler
  TryMenuDelegate.mc          # Try exercise menu handler
  SettingsMenuDelegate.mc     # Settings + sub-menu handlers
  BackgroundServiceDelegate.mc  # Background wake trigger
resources/
  drawables/drawables.xml     # Launcher icon reference
  strings/strings.xml         # App name
manifest.xml                  # Connect IQ manifest (fenix7, Background permission)
monkey.jungle                 # Build manifest
```

## 3 Exercises

| Exercise | Guided | Reminder |
|----------|--------|----------|
| Breathe | Resonance breathing (5.5s in / 5.5s out) | "Slow down and breathe" |
| Observe | 3-2-1 Senses (see, hear, feel) | "Slow down and observe" |
| Feel | Anchor word (Safe/Slow/Here/Feel) | "Slow down and feel" |

## Target Device

- Fenix 7 Sapphire Solar (device ID: `fenix7`)
- Round MIP display, Connect IQ API 4.2.x

## Language

Monkey C. Garmin's proprietary language with JavaScript-like syntax and static typing.

## Key Constraints

- Background temporal events: 5-minute minimum interval (Garmin hard limit). Default frequency is 60 min.
- Haptic vibration: max 8 segments per `vibrate()` call.
- Developer key lives at `~/.ssh/developer_key.der` (with `.pem` alongside). Do not commit these.
- macOS requires MTP client (e.g. OpenMTP) to transfer files to watch.

## Planning

Experiment brief and research notes in memex: `experiments/garmin-breathe/`
