# Mindful Garmin

A mindfulness app for Garmin Fenix 7 that sends periodic vibration nudges throughout the day, each paired with a short grounding exercise.

## What it does

The app vibrates at random intervals during your active hours (default 7:00–20:00) and presents one of three exercises:

| Exercise | Guided mode | Reminder mode |
|----------|-------------|---------------|
| **Breathe** | Resonance breathing — 5.5s inhale, 5.5s exhale with animated circle | "Slow down and breathe" |
| **Observe** | 3-2-1 Senses — notice 3 things you see, 2 you hear, 1 you feel | "Slow down and observe" |
| **Feel** | Anchor word — sit with a word (Safe, Slow, Here, Feel) for 60s | "Slow down and feel" |

A random exercise is chosen each time. In **Guided** mode the app walks you through the full exercise. In **Reminder** mode it shows a short message you dismiss with a button press.

## Settings

Open the app manually and go to Settings to configure:

- **Mode** — Guided or Reminder
- **Start / End Hour** — when nudges are active (default 7:00–20:00)
- **Frequency** — average interval between nudges (30, 60, 90, 120, or 180 min)

## Supported devices

- Garmin Fenix 7 (all variants)

Built for Connect IQ API 4.2+. May work on other round-display Garmin devices with minor manifest changes.

## Build from source

### Prerequisites

- [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) (needs Java 11+)
- A developer signing key

### Generate a developer key (one-time)

```sh
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
```

### Compile

```sh
monkeyc -d fenix7 -f monkey.jungle -o build/app.prg -y /path/to/developer_key.der
```

### Test in simulator

```sh
connectiq &
sleep 3
monkeydo build/app.prg fenix7
```

## Install on watch

Connect your watch to your computer and copy the built app to the watch:

```
GARMIN/Apps/MindfulGarmin.prg
```

On macOS, Garmin watches use MTP (not USB mass storage), so you'll need an MTP client like [OpenMTP](https://openmtp.ganeshrvel.com/) to transfer files:

```sh
brew install --cask openmtp
```

Open OpenMTP, navigate to `GARMIN/Apps/` on the watch side, and drag in `build/app.prg`.

## License

MIT
