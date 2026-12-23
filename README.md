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
    │   ├── quickshell/         # shell.qml, theme/, services/, components/, bar/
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
  `Battery`, `BluetoothState`, `PowerMode`). They hold state and actions; the
  bar and the panels read them, so each piece of logic lives in one place.
- `bar/` and its `modules/`: only drawing. A module picks an icon and colour
  from a service and calls its actions on click.
- `components/`: pieces reused by the bar and the panels (`Capsule`, ...).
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
| `SUPER + B` | Show / hide the bar |
| `SUPER + R` | Restart the bar (Quickshell) |
| `SUPER + ←/→/↑/↓` | Move focus |
| `SUPER + ALT + 1` / `2` | Column: full / half width |
| `SUPER + ALT + C` | Column: cycle preset widths |
| `SUPER + 1…0` | Go to workspace |
| `SUPER + SHIFT + 1…0` | Move window to workspace |
| `SUPER + S` | Toggle scratchpad |
| `SUPER + M` | Exit Hyprland |
| `F6` | Screenshot of an area |

## Development

`make lint` checks every QML, shell and Lua file (qmllint, qmlformat, shellcheck,
shfmt, stylua) without changing anything; `make fmt` formats them in place.
The same check runs before each commit (`.githooks/pre-commit`, enabled by
`install.sh` or `make hooks`) and on GitHub Actions for every push.

```bash
sudo pacman -S --needed make shellcheck shfmt stylua   # qt6-declarative comes with quickshell
make lint
```

## Roadmap

- [ ] Hakuna palette (from the cats photo) applied everywhere
- [x] Quickshell bar with an "island" in the center
- [ ] Wallpaper-based colors with wallust
- [ ] Translucent kitty
- [ ] Neovim as a full IDE (in progress, stage by stage)
- [ ] Dynamic island and panels with Quickshell

## Credits

- rofi themes based on [adi1090x/rofi](https://github.com/adi1090x/rofi) (GPL-3.0)
- cava shaders from the [cava](https://github.com/karlstav/cava) examples
- Inspiration: [impasto](https://github.com/andreumassanet/impasto)

## License

[GPL-3.0](LICENSE)
