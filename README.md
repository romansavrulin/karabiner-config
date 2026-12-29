# Karabiner Elements Config

Personal keyboard remapping for macOS using [Karabiner-Elements](https://karabiner-elements.pqrs.org/). All remapping is implemented as complex modifications — no simple modifications used.

For correct and fast language switch, use the following terminal commands

```bash
defaults write kCFPreferencesAnyApplication TSMLanguageIndicatorEnabled 1
defaults write -g ApplePressAndHoldEnabled -bool false
```

## Mission Control on another Mac

Install this profile and run the following commands from the repository root as the logged-in user. The script requires Swift (Xcode Command Line Tools) and macOS `activateSettings`. It changes only the current user's Mission Control arrow shortcuts.

```sh
swift scripts/mission-control.swift apply
swift scripts/mission-control.swift check
```

`check` is read-only and exits with status 1 if any of the eight assignments differs. Run it before setup to preview the current state. If `apply` reports custom or disabled shortcuts, review them in System Settings → Keyboard → Keyboard Shortcuts → Mission Control. Use `apply --force` only if you want to replace those assignments.

The script moves Mission Control and Spaces to `Ctrl+Option+Cmd+Arrow`, including the Shift variants. Karabiner translates the usual `Ctrl+Arrow` shortcuts outside Windows App sessions. Inside a session (`AXScrollArea`), Windows receives `Ctrl+Arrow` for text navigation. The triple modifier remains available for switching desktops.

Before making changes, the script saves the affected entries to `~/Library/Application Support/karabiner-config/mission-control.plist`. Reapplying an already configured profile leaves that backup intact. To undo setup, disable the “Mission Control outside Windows sessions” rule in Karabiner and run:

```sh
swift scripts/mission-control.swift restore
```

Restore requires a backup from this Mac and stops if the shortcuts have changed since setup.

## Profile: `Internal`

Single active profile targeting the built-in (ANSI) keyboard. Two external keyboards are explicitly **ignored** (they have their own firmware-level mapping).

---

## Layer System

Two custom layers implemented via `set_variable`:

| Layer | Trigger | Reset |
|-------|---------|-------|
| **nav_layer** | Hold `Space` | Release `Space` |
| **num_layer** | Hold `Right Cmd` while `nav_layer` is active | Release `Space` |

Tapping `Space` alone (within 150 ms) still sends a regular space.

---

## Rules

### 1. F-Key Row — tap vs. hold

Tap sends the media/system action; hold sends the real Fn key.

| Key | Tap | Hold |
|-----|-----|------|
| F1  | Brightness ↓ | F1 |
| F2  | Brightness ↑ | F2 |
| F3  | Mission Control | F3 |
| F4  | F4 | F4 |
| F5  | Dictation | F5 |
| F6  | F6 | F6 |
| F7  | ⏮ Rewind | F7 |
| F8  | ⏯ Play/Pause | F8 |
| F9  | F9 | F9 |
| F10 | 🔇 Mute | F10 |
| F11 | 🔉 Volume ↓ | F11 |
| F12 | 🔊 Volume ↑ | F12 |

Threshold: 135 ms (slightly higher than the global default of 120 ms).

---

### 2. Caps Lock — tap vs. hold

| Action | Result |
|--------|--------|
| Tap alone | Toggle Caps Lock (real toggle via `vk_none` sequence) 
| Hold | Left Shift |
| `Right Cmd` + Caps Lock | Send actual Caps Lock keycode |

When `nav_layer` is active, Caps Lock is remapped (see Navigation Layer below).

---

### 3. Navigation Layer  (hold `Space`)

#### Cursor & Editing

```
  Nav layer active (hold Space)
  ┌───┬───┬───┬───┬───┬───┬───┬───┬───┬───┬───┬───┐
  │   │   │   │   │   │   │   │ u │ i │ o │ p │   │
  │   │   │   │   │   │   │   │ 7 │ ↑ │ ⌫ │BS │   │
  ├───┼───┼───┼───┼───┼───┼───┼───┼───┼───┼───┼───┤
  │CL │ a │ s │ d │ f │ g │ h │ j │ k │ l │ ; │ ' │
  │⌘⇥ │^  │⇧  │⌥  │⌘  │ = │ - │ ← │ ↓ │ → │ : │ " │
  ├───┼───┼───┼───┼───┼───┼───┼───┼───┼───┼───┼───┤
  │ z │   │ c │ v │ b │ n │ m │ , │ . │ / │   │   │
  │⇧· │   │ # │ / │   │   │↩  │ ( │   │ , │   │   │
  └───┴───┴───┴───┴───┴───┴───┴───┴───┴───┴───┴───┘
              │       Space (held)        │
```

| Key | Action |
|-----|--------|
| `j` | ← Left Arrow |
| `k` | ↓ Down Arrow |
| `l` | → Right Arrow |
| `i` | ↑ Up Arrow |
| `o` | ⌫ Backspace |
| `tab` | Escape |
| `m` | Return/Enter |
| `z` | Sticky Left Shift |

#### Homerow Modifiers (nav_layer)

| Key | Modifier |
|-----|----------|
| `a` | Left Control |
| `s` | Left Shift |
| `d` | Left Option |
| `f` | Left Command |

Combine with arrow keys, e.g. `Space`+`f`+`j` = `Cmd+Left`.

#### App & Tab Switching

Hold `Space` and press `Caps Lock` or `Left Shift` to open the app switcher. Space keeps Command held on macOS and Alt held in Windows until you release Space. On both systems, hold Caps Lock to cycle forward repeatedly or Left Shift to cycle backward repeatedly.

| Combo | Action |
|-------|--------|
| `Caps Lock` | Next app |
| `Left Shift` | Previous app |
| `Ctrl`+`Caps Lock` | Ctrl+Tab (next tab) |
| `Left Control` (ZMK kb only) | Ctrl+Shift+Tab (prev tab) |

#### Layout-Independent Symbols

These are emitted regardless of whether the OS input source is EN or RU:

| Key | Tap | Hold |
|-----|-----|------|
| `h` | `-` | `_` |
| `g` | `+` | `=` |
| `t` | `` ` `` | `~` |
| `e` | `%` | `&` |
| `w` | `@` | `$` |
| `c` | `#` | `^` |
| `v` (EN) | `/` | `\|` |
| `v` (RU) | `\|` | `\|` |
| `semicolon` (EN) | `:` | `;` |
| `semicolon` (RU) | `:` | `$` |
| `quote` (RU) | `"` | `'` |
| `comma` (EN) | `(` | `<` |
| `slash` (EN) | `,` | `.` |

#### Volume (nav_layer)

Dedicated Vol Up / Vol Down shortcuts mapped within the nav layer.

#### Flycut (clipboard manager)

`Space`+`Shift`+`x` → triggers Flycut (`Cmd+Shift+V`).

#### Dictation

Dedicated dictation shortcut active within the nav layer.

---

### 4. Num Layer  (hold `Space`, then `Right Cmd`)

A numpad-style layer activated on top of the nav layer. Layout matches the right-hand home row:

```
  Num layer active (Space held + Right Cmd held)
  ┌───┬───┬───┬───┬───┬───┬───┬───┬───┬───┬───┬───┐
  │   │   │   │   │   │   │   │ u │ i │ o │ p │   │
  │   │   │   │   │   │   │   │ 7 │ 8 │ 9 │ BS│   │
  ├───┼───┼───┼───┼───┼───┼───┼───┼───┼───┼───┼───┤
  │   │   │   │   │   │   │   │ j │ k │ l │   │   │
  │   │   │   │   │   │   │   │ 4 │ 5 │ 6 │   │   │
  ├───┼───┼───┼───┼───┼───┼───┼───┼───┼───┼───┼───┤
  │   │   │   │   │   │   │ m │ , │ . │   │   │   │
  │   │   │   │   │   │   │ 1 │ 2 │ 3 │   │   │   │
  └───┴───┴───┴───┴───┴───┴───┴───┴───┴───┴───┴───┘
                    │ R⌘ │   R⌥  │
                    │  0 │   .   │
```

| Key | Output |
|-----|--------|
| `m` | 1 |
| `,` | 2 |
| `.` | 3 |
| `j` | 4 |
| `k` | 5 |
| `l` | 6 |
| `u` | 7 |
| `i` | 8 |
| `o` | 9 |
| `Right Cmd` | 0 |
| `Right Alt` | . (keypad period) |
| `p` | ⌫ Backspace |

---

### 5. Language & Register Switch

#### Windows App sessions

These shortcuts apply inside the remote desktop (`AXScrollArea`). Press the keys in the order shown and hold Space until the last key is released.

| Shortcut | Action |
|---|---|
| `Space + D + Caps Lock` | Toggle the Mac's Caps Lock state directly through IOKit. |
| `Caps Lock` | Switch English/Russian on the Mac and send Alt+Shift to Windows. |
| `Space + X` | Switch only the Mac input source between English and Russian to correct a mismatch. |
| `Space + B` | Tap B for an asterisk or hold B for a backslash. |
| `Option + Backspace` or `Space + D + O` | Delete the previous word using Ctrl+Backspace. |
| `Command + Backspace` or `Space + F + O` | Delete to the start of the line using Shift+Home followed by Backspace. |

Keep `scripts/caps-lock.swift` under `~/.config/karabiner/scripts/` and install the Xcode Command Line Tools for local Caps Lock control. Windows must use Alt+Shift to toggle between English and Russian. Karabiner cannot read the guest layout.

At the start of a line, Shift+Home may select nothing and Backspace can join the previous line. The line deletion shortcut does not repeat.

#### PuntoSwitcher

Two always-active rules integrating with [PuntoSwitcher](https://yandex.ru/soft/punto/):

- **Language toggle** — switches between EN and RU input sources.
- **Register switch** — toggles Punto's case-change function.

---

### 6. Yo

A single-key shortcut to type `ё` / `Ё` regardless of the current input layout.

---

### 7. Autoshift  (alphabets)

Hold any alphabetic key slightly longer than the threshold (~120 ms) to produce the shifted (uppercase) version instead. Uses `to_if_held_down` + `to_after_key_up` pattern. Works on both EN and RU layouts, including special handling for comma/period/slash in RU.

---

### 8. Column Key Placement Remap

Device-conditional remap to correct physical key position differences between staggered-row (Apple internal, standard keyboards) and column-stagger (ZMK-based split) keyboards:

- Swaps `m`/`n`, `` ` `` and a few other keys depending on which keyboard is active.
- Uses `device_if` / `device_unless` + `event_changed_if` conditions to avoid double-firing.

---

## Timing Parameters

| Parameter | Global default | Per-rule overrides |
|-----------|---------------|-------------------|
| `to_if_held_down_threshold_milliseconds` | 120 ms | 130–135 ms (F-keys, some symbols) |
| `to_if_alone_timeout_milliseconds` | default | 150 ms (Space), 250 ms (Caps Lock) |
| `simultaneous_threshold_milliseconds` | default | 1 ms (Caps Lock dual-role) |

---

## Devices

| Vendor ID | Product ID | Treatment |
|-----------|-----------|-----------|
| 10205 | 257 | Ignored (handled by its own firmware) |
| 3118 | 4097 | Ignored (handled by its own firmware) |
| 7504 | 24926 | ZMK keyboard — device-specific rules apply |

---

## Assets / Community Presets

Under `assets/complex_modifications/` (not auto-loaded — import manually via Karabiner's UI if needed):

| File | Description |
|------|-------------|
| `1682800185.json` | Swap Cmd↔Ctrl in Microsoft Remote Desktop and Ericom Blaze |
| `1682069287.json` | Full Autoshift preset (community version) |

---

## Repository Layout

```
karabiner/
├── karabiner.json              # Main config (single profile "Internal")
├── assets/
│   └── complex_modifications/  # Optional community presets
│       ├── 1682800185.json     # RDP Cmd/Ctrl swap
│       └── 1682069287.json     # Autoshift preset
└── automatic_backups/          # Date-stamped auto-backups (git-ignored)
```
