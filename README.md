# hakuna-dots

> *Hakuna Matata* — no worries, just a cozy desktop.

**Hakuna** is my Arch Linux + Hyprland rice, named after my two cats, **Zimba** and **Timón**.
Its palette comes from them: ink black, ginger orange, cream and the yellow-green of their eyes.

> 🚧 Work in progress. Screenshots coming soon.

## Components

| Role | Program |
|---|---|
| Window manager | [Hyprland](https://hypr.land) (Lua config, scrolling layout) |
| Bar | [Quickshell](https://quickshell.org) (own config, layout inspired by [impasto](https://github.com/andreumassanet/impasto)) |
| Launcher and menus | [rofi](https://github.com/davatorium/rofi) |
| Lock screen | [hyprlock](https://github.com/hyprwm/hyprlock) |
| Terminal | [kitty](https://sw.kovidgoyal.net/kitty/) |
| Editor | [Neovim](https://neovim.io) (built by hand, `vim.pack`) |
| Wallpaper | [awww](https://github.com/LGFae/awww) |
| System monitor | [btop](https://github.com/aristocratos/btop) |
| Audio visualizer | [cava](https://github.com/karlstav/cava) |

## Repository layout

`home/` mirrors your `$HOME` and is linked into it with [GNU Stow](https://www.gnu.org/software/stow/),
so you keep editing files in `~/.config` as usual and git sees every change.

```
hakuna-dots/
├── install.sh                  # dependencies + backup + stow
├── Makefile                    # make lint / make fmt (see Development)
├── scripts/                    # repo tooling (not linked into $HOME)
└── home/
    ├── .config/
    │   ├── hypr/               # hyprland.lua, modules/*.lua, local.lua.example
    │   ├── quickshell/         # shell.qml, theme/, services/, components/, bar/, panels/
    │   ├── wallust/            # colours from the wallpaper (run on each change)
    │   ├── rofi/
    │   ├── kitty/
    │   ├── nvim/
    │   ├── btop/
    │   └── cava/
    └── .local/bin/
        └── askpass-rofi        # rofi password prompt for sudo -A and SSH
```

### Quickshell layout

- `services/`: singletons that talk to the system (`NetworkState`, `Audio`,
  `Battery`, `BluetoothState`, `PowerMode`, `Power`, `Wallpapers`) plus `Panels`, which
  panel is open. They hold state and actions; the
  bar and the panels read them, so each piece of logic lives in one place.
- `bar/` and its `modules/`: only drawing. A module picks an icon and colour
  from a service and calls its actions on click.
- `components/`: pieces reused by the bar and the panels (`Capsule`, `Pill`,
  `Toggle`, `SignalBars`, ...).
- `panels/`: the Wi-Fi panel (drops down in a box under the island) and the wallpaper
  selector and the power menu (full-screen windows, created only while open).
- `theme/Theme.qml`: colours, sizes and motion.

Quickshell turns each folder into a module, so files import
`qs.services`, `qs.theme`, ... instead of relative paths. Editing a singleton
needs a restart (`SUPER + R`); other files reload on save.

## Installation

Requires **Arch Linux**.

```bash
git clone https://github.com/Kevin7908/hakuna-dots.git ~/hakuna-dots
cd ~/hakuna-dots
./install.sh --dry-run   # preview: shows every step without changing anything
./install.sh
```

The installer:

1. Installs the packages listed at the top of [`install.sh`](install.sh).
2. Moves any config it would replace to `~/.local/state/hakuna-dots/backups/<date>/`.
3. Links `home/` into `$HOME` with Stow and creates `~/.config/hypr/local.lua`.

Use `./install.sh --skip-packages` to only back up and link the configs.
To unlink everything: `stow -D -t ~ home`.

### Machine-specific settings

The repo ships generic defaults: automatic monitor setup and the `us` keyboard layout.
Your own monitor, keyboard layout and similar tweaks go in `~/.config/hypr/local.lua`.
Git ignores that file, and Hyprland loads it last.
See [`local.lua.example`](home/.config/hypr/local.lua.example).

## Keybindings

`SUPER` is the main modifier.

| Keys | Action |
|---|---|
| `SUPER + Q` | Terminal (kitty) |
| `SUPER + C` | Close window |
| `SUPER + G` | App launcher (rofi) |
| `SUPER + E` | File manager |
| `SUPER + V` | Toggle floating |
| `SUPER + P` | Pseudo-tile |
| `SUPER + W` | Wallpaper selector |
| `SUPER + N` | Wi-Fi panel (also a click on the Wi-Fi icon) |
| `SUPER + B` | Show / hide the bar |
| `SUPER + R` | Restart the bar (Quickshell) |
| `SUPER + ←/→/↑/↓` | Move focus |
| `SUPER + ALT + 1` / `2` | Column: full / half width |
| `SUPER + ALT + C` | Column: cycle preset widths |
| `SUPER + 1…0` | Go to workspace |
| `SUPER + SHIFT + 1…0` | Move window to workspace |
| `SUPER + S` / `SUPER + SHIFT + S` | Toggle scratchpad / move window to it |
| `SUPER + wheel` | Next / previous workspace |
| `SUPER + left / right drag` | Move / resize window |
| `SUPER + M` | Power menu (also the last icon of the bar) |
| `F6` | Screenshot of an area (file + clipboard) |
| Volume, mic, brightness and media keys | What they say |

Inside the wallpaper selector: `← →` or the wheel to move, `Enter` or a double
click to apply, `R` for a random one, `Esc` or a click outside to close.

Inside the power menu: arrows and `Enter`, the mouse, or the letter of each action;
`Esc` goes back. While pacman is running, Timón guards restart and shutdown: hold
`Enter` or the click to do it anyway.

## Development

`make lint` checks every QML, shell and Lua file (qmllint, qmlformat, shellcheck,
shfmt, stylua) without changing anything; `make fmt` formats them in place.
The same check runs before each commit (`.githooks/pre-commit`, enabled by
`install.sh` or `make hooks`) and on GitHub Actions for every push.

```bash
sudo pacman -S --needed make shellcheck shfmt stylua python   # qt6-declarative comes with quickshell
make lint
```

Two rules, also checked by `make lint`:

- **400 lines per file at most.** Split a longer one into smaller pieces.
- **Reuse before writing.** Look in `components/`, `services/` and `theme/` first.
  If something is needed twice, move it there and use it from both places.
  The check fails on 8 equal lines in two places, or a hex colour in QML
  outside `Theme.qml`. A justified exception has `lint-reuse: allow` in a
  comment on the line above.

Branches: `main` is what people install, `dev` collects finished work, and each
change starts from `dev` in its own branch (`feat/...`, `fix/...`, `chore/...`).

## Roadmap

- [ ] Hakuna palette (from the cats photo) applied everywhere
- [x] Quickshell bar with an "island" in the center
- [x] Wallpaper selector
- [x] Translucent kitty
- [ ] Neovim as a full IDE (in progress, stage by stage)
- [x] Wi-Fi panel under the island
- [x] Power menu with Zimba's eyes

## Credits

- rofi themes based on [adi1090x/rofi](https://github.com/adi1090x/rofi) (GPL-3.0)
- cava shaders from the [cava](https://github.com/karlstav/cava) examples
- Inspiration: [impasto](https://github.com/andreumassanet/impasto)

## License

[GPL-3.0](LICENSE)
