# Indus Pulse

A Flutter app that shows how high the Indus is at Guddu, Sukkur and Kotri, with live weather, in English, Urdu and Sindhi. Matte black and gray, with animation that shows what changed.

> **River readings are samples.** They are made up to show how the app works. The flood limits are the real ones from Pakistan's Flood Forecasting Division (FFD), and the weather is live. This is not an official government app.

## Demo

[![Indus Pulse home screen](screenshots/01-home.jpg)](https://aliahmedkhoso.dev/videos/indus-pulse-flutter-app.mp4)

Select the picture to watch the 45-second video, narrated in Urdu.

## Screenshots

| Home | River journey | Barrage details | Weather |
| --- | --- | --- | --- |
| ![Home](screenshots/01-home.jpg) | ![River journey](screenshots/02-river.jpg) | ![Barrage details](screenshots/03-barrage.jpg) | ![Weather](screenshots/04-weather.jpg) |

| Alerts | Home in Urdu | Alerts in Sindhi | A missing reading |
| --- | --- | --- | --- |
| ![Alerts](screenshots/05-alerts.jpg) | ![Home in Urdu](screenshots/06-home-urdu.jpg) | ![Alerts in Sindhi](screenshots/07-alerts-sindhi.jpg) | ![A missing reading](screenshots/08-missing-reading.jpg) |

## How to run it

You need a Mac with Xcode and [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer.

```bash
git clone https://github.com/Ali-Khoso/indus-pulse-flutter-app.git
cd indus-pulse-flutter-app
flutter pub get
flutter run
```

Run the tests with `flutter test`. They open every screen in all three languages, at three phone sizes and two text sizes.

The project is set up for iPhone. To try Android, run `flutter create --platforms=android .` first. It has not been tested there.

## What it does

- **Home:** the screen is a gauge. The water rises to the barrage's flow, beside its flood limits.
- **River journey:** scroll down the Indus from Guddu to the Arabian Sea.
- **Barrage details:** seven days of flow and the five official flood limits.
- **Weather:** live from Open-Meteo. The last copy is saved for when you are offline.
- **Alerts:** which limits have been passed, and emergency numbers.
- **Honest gaps:** a missing or zero reading is shown as "No reading", never as safe. Old readings say how old they are.

## The animations

| What moves | Where | Flutter tools |
| --- | --- | --- |
| Water rises and waves drift | `lib/widgets/water.dart` | `CustomPainter`, `TweenAnimationBuilder` |
| River flows | `lib/widgets/river_painter.dart` | `PathMetric.extractPath` |
| Card grows into a screen | `lib/screens/river_screen.dart` | `OpenContainer` |
| Chart draws itself | `lib/widgets/flow_chart.dart` | `PathMetric`, `Interval` |
| Skies fade into each other | `lib/widgets/sky_painter.dart` | `AnimatedSwitcher` |
| Screens change | `lib/screens/shell.dart` | `FadeThroughTransition` |
| Buttons press, warnings pulse | `lib/widgets/motion.dart` | `AnimatedScale`, `AnimationController` |

When the phone's reduce motion setting is on, everything goes straight to its final state.

## Where the data comes from

- **Weather:** [Open-Meteo](https://open-meteo.com), free for non-commercial use.
- **Flood limits:** [FFD, Indus page](https://ffd.pmd.gov.pk/rivers/indus).
- **River readings:** `assets/data/sample_readings.json`. FFD has no public feed for apps that I could find. A live source can replace the sample in `lib/data/river_repository.dart`.

## Where the pictures are

| Folder | What is in it |
| --- | --- |
| `screenshots/` | Screenshots of the running app only |
| `assets/icons/` | The app icon's source |
| `ios/Runner/Assets.xcassets/` | The icon sizes iOS needs |

The demo video is in the [portfolio repo](https://github.com/Ali-Khoso/portfolio).

Fonts: Newsreader, Instrument Sans and Noto Naskh Arabic, under the SIL Open Font License (see `assets/fonts/`).
