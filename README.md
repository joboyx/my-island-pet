<h1 align="center">My Island Pet</h1>

<p align="center"><strong>A tiny pet that naps in your MacBook notch.</strong></p>

<p align="center">A macOS menu bar app that turns the MacBook camera notch into a Dynamic Island–style home for a virtual pet. Hover the notch to feed it, pet it, put it to sleep, or play a snack-catching mini-game.</p>

<p align="center">
  <a href="Package.swift"><img src="https://img.shields.io/badge/macOS-13%2B-000000.svg?logo=apple&logoColor=white" alt="macOS 13 or newer"></a>
  <a href="Package.swift"><img src="https://img.shields.io/badge/Swift-5.9%2B-f05138.svg?logo=swift&logoColor=white" alt="Swift 5.9 or newer"></a>
  <a href="#how-it-works"><img src="https://img.shields.io/badge/built%20with-SwiftUI%20%C2%B7%20AppKit-0a84ff.svg" alt="Built with SwiftUI and AppKit"></a>
</p>

<p align="center">
  <a href="#faq"><img src="https://img.shields.io/badge/Dock%20icon-none-2ea44f.svg" alt="Dock icon: none, menu bar only"></a>
  <a href="#does-it-need-the-internet-or-collect-data"><img src="https://img.shields.io/badge/network-none-2ea44f.svg" alt="Network access: none"></a>
</p>

<p align="center">
  <a href="#run"><strong>Run</strong></a> ·
  <a href="#features">Features</a> ·
  <a href="#how-to-play">How to play</a> ·
  <a href="#faq">FAQ</a>
</p>

## Features

- **Lives in the notch.** When collapsed, two small black wings hug the camera notch: the pet on the left, its mood on the right (`SLEEP`, `DROWSY`, `HUNGRY`, `HAPPY`, `STUFFED`).
- **Hover to expand.** Move the pointer onto the island and it grows into a 520 × 300 tray. Move away and it folds back into the notch.
- **Needs that change over time.** Every 0.8 seconds, hunger and sleepiness rise a little and happiness falls a little. The mood follows the three values.
- **Four actions.** Feed, Pet, Nap or Wake, and Play. Click the quote icon in the speech bubble for a new line from the pet.
- **Snack Catch.** A 12-second mini-game: tap the falling fruit before it drops. The island stays open until the game ends, and the best score is saved between launches.
- **Menu bar only.** A moon icon in the menu bar shows, hides or quits the pet. The app has no Dock icon.

## Run

Requirements: macOS 13 or newer, Swift 5.9 or newer (the Command Line Tools are enough; no Xcode project).

```bash
./build-app.sh
open "dist/My Island Pet.app"
```

`./build-app.sh` runs `swift build -c release` and puts the app with its sprites in `dist/`. If macOS blocks the app on first open (for example, after you copy it to another Mac), go to System Settings > Privacy & Security and click **Open Anyway**. On macOS 13 and 14 you can also right-click the app and choose **Open**.

## How to play

1. Hover the top-center island.
2. Click **Feed** or **Pet**: the belly bounces and the Hunger, Joy and Sleep bars move. The mood changes when a need crosses a threshold.
3. Click **Play** and tap the falling berries for 12 seconds.
4. Use the moon icon in the menu bar for **Show Pet**, **Hide Pet** and **Quit**.

## How it works

An AppKit `NSPanel` floats over the menu bar at the notch. It does not take focus from the app you use. A tracking view expands the panel on hover, and SwiftUI draws the collapsed wings and the expanded tray. The app is a menu bar agent (`LSUIElement`), so it has no Dock icon.

## FAQ

### Does it work on a Mac without a notch?

Yes. On a Mac without a notch, the pet floats as an island at the top center of the main screen.

### How do I hide or quit the notch pet?

Click the moon icon in the menu bar, then choose **Hide Pet** or **Quit**. **Show Pet** brings it back.

### Does it need the internet or collect data?

No. The app makes no network requests. It saves only the best Snack Catch score, in the app's local preferences. Hunger, happiness and sleepiness start again at each launch.

## Notes

- The pet sprites are fan-made drawings.
- Notch window foundation inspired by [notch-kit](https://github.com/aishwaryaashok14/notch-kit).
- Default branch: `develop`. See [AGENTS.md](./AGENTS.md) for contributor and agent guidelines.
