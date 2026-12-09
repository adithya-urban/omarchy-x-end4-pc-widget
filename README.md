# omarchy x end4-pc widget

Desktop canvas widgets, floating utility overlays, and an interactive **Widget Studio** picker for **Omarchy** (`omarchy-shell`), adapted from [`pctrade/end4-pC`](https://github.com/pctrade/end4-pC) without replacing Omarchy's bar, dock, lock screen, or notification system.

## Included Widgets

### Desktop Canvas (13 widgets, drag-to-move & lockable)
- **Clock** · **World Clock** · **Calendar** · **Timers**
- **Weather** (`wttr.in`) · **Media & Synced Lyrics** (MPRIS + `lrclib.net`) · **Audio Visualizer** (`cava`)
- **System Resources** (CPU, RAM, Disk) · **User Card**
- **Todo List** · **Desktop Notes** · **Custom Text** · **Pinned Image**

### Floating Overlays (10 tools)
- **Drop Shelf** · **Scratchpad** · **Pomodoro** · **Volume Mixer** (PipeWire)
- **Screen Recorder** (`gpu-screen-recorder`) · **Football Tracker**
- **Crosshair** · **Screen Frame** · **Equalizer** (`easyeffects`) · **Song Recognition** (`songrec`)

## Install

```bash
omarchy plugin add https://github.com/adithya-urban/omarchy-x-end4-pc-widget.git --enable
omarchy bar put adithya.widget-studio --section right
```

Optional packages for audio visualizer, equalizer, and song recognition (Arch Linux):

```bash
sudo pacman -S --needed cava easyeffects songrec
```

## Keybinding

Add to `~/.config/hypr/bindings.lua` and run `hyprctl reload`:

```lua
o.bind("SUPER + SHIFT + W", "Widget Studio", "omarchy-shell shell toggle adithya.widget-studio")
```

## Usage

- Press **`SUPER + SHIFT + W`** or click the bar button to open **Widget Studio**.
- Toggle any desktop widget or floating overlay, search by name/category, lock or reset positions, and customize Weather city, custom banner text, pinned image path, or crosshair size under **Quick Customize**.
- Right-click the bar button to toggle drag-lock for desktop widgets.
- State persists to `~/.local/state/omarchy/widget-studio.json`.

## Credits

- Widget designs and concepts adapted from [`pctrade/end4-pC`](https://github.com/pctrade/end4-pC) and [`end-4/dots-hyprland`](https://github.com/end-4/dots-hyprland).
- Built natively for Omarchy (`omarchy-shell`).
