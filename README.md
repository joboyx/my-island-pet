# My Island Pet

macOS notch pet — a Snorlax buddy that lives in your MacBook **notch / Dynamic Island** bar.

Repo: [joboyx/my-island-pet](https://github.com/joboyx/my-island-pet) · default branch `develop`

Hover the camera notch → island expands → feed, pet, nap, or play **Snack Catch**.

## Run

```bash
./build-app.sh
open "dist/My Island Pet.app"
```

Menu bar: moon icon → Show / Hide / Quit.

## Demo tips (for a non-dev teacher)

1. Hover the top-center island
2. Hit **Feed** / **Pet** — belly bounces, mood changes
3. Hit **Play** — tap falling berries for 12s
4. Point at the menu-bar app: “this is a tiny Mac app we built”

## Notes

- Works on notched MacBooks; on non-notch Macs it floats as a top-center island
- Agent app (`LSUIElement`) — no Dock icon
- Fan-made chibi character (not official Pokémon art)
- Notch window foundation inspired by [notch-kit](https://github.com/aishwaryaashok14/notch-kit)

See [AGENTS.md](./AGENTS.md) for contributor / agent guidelines.
