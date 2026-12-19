# hakuna-dots

> *Hakuna Matata* — no worries, just a cozy desktop.

**Hakuna** is my Arch Linux + Hyprland rice, named after my two cats, **Zimba** and **Timón**.
Its palette comes from them: ink black, ginger orange, cream and the yellow-green of their eyes.

> 🚧 Work in progress. Screenshots coming soon.

## Components

| Role | Program |
|---|---|
| Window manager | [Hyprland](https://hypr.land) (Lua config, scrolling layout) |
| Bar | [Waybar](https://github.com/Alexays/Waybar) |
| Launcher and menus | [rofi](https://github.com/davatorium/rofi) |
| Terminal | [kitty](https://sw.kovidgoyal.net/kitty/) |
| Editor | [Neovim](https://neovim.io) (built by hand, `vim.pack`) |
| Wallpaper | [awww](https://github.com/LGFae/awww) |
| System monitor | [btop](https://github.com/aristocratos/btop) |
| Audio visualizer | [cava](https://github.com/karlstav/cava) |

## Repository layout

Each top-level folder is a [GNU Stow](https://www.gnu.org/software/stow/) package that mirrors `$HOME`:

```
hakuna-dots/
├── hypr/.config/hypr/       # hyprland.lua + modules/*.lua
├── waybar/.config/waybar/   # config.jsonc, style.css, scripts/
├── rofi/.config/rofi/
├── kitty/.config/kitty/
├── nvim/.config/nvim/
├── btop/.config/btop/
└── cava/.config/cava/
```

## Installation

> ⚠️ Back up your own configs first. Stow refuses to overwrite existing files.

```bash
sudo pacman -S --needed git stow hyprland waybar rofi kitty neovim btop cava \
    brightnessctl playerctl grim slurp wl-clipboard networkmanager power-profiles-daemon \
    awww ttf-jetbrains-mono-nerd

git clone https://github.com/Kevin7908/hakuna-dots.git ~/hakuna-dots
cd ~/hakuna-dots
stow -t ~ hypr waybar rofi kitty nvim btop cava   # or only the packages you want
```

To remove a package's links: `stow -D -t ~ <package>`.

## Keybindings

`SUPER` is the main modifier.

| Keys | Action |
|---|---|
| `SUPER + Q` | Terminal (kitty) |
| `SUPER + C` | Close window |
| `SUPER + G` | App launcher (rofi) |
| `SUPER + E` | File manager |
| `SUPER + V` | Toggle floating |
| `SUPER + B` | Show / hide Waybar |
| `SUPER + ←/→/↑/↓` | Move focus |
| `SUPER + ALT + 1` / `2` | Column: full / half width |
| `SUPER + ALT + C` | Column: cycle preset widths |
| `SUPER + 1…0` | Go to workspace |
| `SUPER + SHIFT + 1…0` | Move window to workspace |
| `SUPER + S` | Toggle scratchpad |
| `SUPER + M` | Exit Hyprland |
| `F6` | Screenshot of an area |

## Roadmap

- [ ] Hakuna palette (from the cats photo) applied everywhere
- [ ] Minimal Waybar with an "island" in the center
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
