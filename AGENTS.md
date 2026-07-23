# Repository Guidelines

Personal macOS notch pet app (**my-island-pet**). A SwiftUI + AppKit floating island that hugs the MacBook camera notch and hosts a Snorlax-style virtual pet.

## Project Structure & Module Organization

```
my-island/                  # local folder name (GitHub repo: joboyx/my-island-pet)
├── Package.swift           # SPM executable package
├── build-app.sh            # release build → dist/*.app
├── MyIslandPet/            # all app sources + resources
│   ├── MyIslandPetApp.swift
│   ├── IslandAppDelegate.swift
│   ├── Notch*.swift        # notch panel / shape / window (foundation)
│   ├── Snorlax*.swift      # pet state + character UI
│   ├── NotchContentView.swift
│   ├── Info.plist          # CFBundleName My Island Pet / id com.joboy.myislandpet
│   └── Resources/          # mood sprites (PNG)
├── dist/                   # generated .app (gitignored)
└── .build/                 # SPM build (gitignored)
```

Common change paths:

- Pet behavior / mini-game → `MyIslandPet/SnorlaxPet.swift`
- Collapsed/expanded island UI → `MyIslandPet/NotchContentView.swift`
- Character rendering / sprites → `MyIslandPet/SnorlaxView.swift` + `Resources/`
- Notch hover expand/collapse → `MyIslandPet/NotchWindow.swift`

## Build, Test, and Development Commands

No npm/Xcode project — SwiftPM + script:

```bash
./build-app.sh
open "dist/My Island Pet.app"
```

Equivalent:

```bash
swift build -c release
```

Requirements: macOS 13+, Swift 5.9+ (Command Line Tools is enough). First Gatekeeper open: right-click → Open.

There is no automated test suite yet. Pre-push check for this repo = successful `./build-app.sh`.

## Coding Conventions

- SwiftUI for UI; AppKit `NSPanel` for the non-activating notch overlay
- Keep collapsed wings minimal; expanded tray is the main interaction surface
- Background of the island shape stays black so it merges with the hardware notch
- Fan-made sprites only (do not drop official Pokémon assets into `Resources/`)

## Commit & Pull Request Guidelines

- Conventional commits: `feat: …`, `fix: …`, `chore: …` (no Jira scope required)
- **Okay to commit and push straight to `develop`.** Feature branches / PRs are optional for this personal repo.
- Default branch: `develop`
- Local git identity for this repo should use personal email (`joboyx@gmail.com`), not work email — set with `git config user.email` (already expected for local clones)

## Agent Notes

- Do not commit `.build/`, `dist/`, or `.DS_Store`
- After renaming package/target, update `build-app.sh` bundle name (`MyIslandPet_MyIslandPet.bundle`) and `Info.plist` executable / bundle id together
- Sprite PNGs live under `MyIslandPet/Resources/` and are copied via SPM `resources: [.copy("Resources")]`
- Hover expands the island; snack mini-game blocks collapse until it ends
