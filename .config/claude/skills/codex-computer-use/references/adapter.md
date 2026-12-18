# Adapter details

- `app` accepts a display name, full app path, or bundle identifier. Try the name first; if a call fails, retry with the bundle id from `list_apps`. Do not call `list_apps` just to resolve a name.
- `press_key` uses xdotool syntax (`Return`, `Tab`, `super+c`, `Up`, `KP_0`) and targets the given app, so it cannot trigger global shortcuts.
- `scroll` needs an `element_index`; use the scrollable element, or the window (index 0) when nothing narrower exists. Use `scroll` rather than `drag` for scrolling.
- `perform_secondary_action` only takes an action the tree lists for that element (e.g. "Raise", "Show Menu"). Do not guess action names.
- `select_text` takes the text exactly as the tree shows it; add `prefix`/`suffix` to disambiguate.

## iPhone Mirroring

- iPhone Mirroring returns screenshots only, with no tree for the phone's contents, so act by coordinates. ⌘1 Home Screen, ⌘2 App Switcher, ⌘3 Spotlight. Tap the center of app icons. Horizontal paging on the Home Screen was unreliable, and the mirror can go blank or disconnect; if it does, ask the user to reconnect.
