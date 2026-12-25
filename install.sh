#!/usr/bin/env bash
#
# hakuna-dots installer
# Installs the dependencies, backs up the configs it would replace and links
# home/ into $HOME with GNU Stow.
#
# Usage: ./install.sh [--dry-run] [--skip-packages] [--help]

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.local/state/hakuna-dots/backups/$(date +%Y%m%d-%H%M%S)"

DRY_RUN=false
SKIP_PACKAGES=false

# Official repositories
PACMAN_PKGS=(
    # Core
    hyprland hyprlock stow git
    # Apps
    kitty rofi neovim btop cava dolphin
    # Shell (bar, dynamic island and panels)
    quickshell
    # Wallpaper
    awww
    # Bar helpers and controls
    networkmanager network-manager-applet power-profiles-daemon python-gobject
    wireplumber pavucontrol playerctl brightnessctl libnotify
    # Screenshots
    grim slurp wl-clipboard
    # Qt theming and fonts
    qt6ct ttf-jetbrains-mono-nerd
)

# AUR (installed with yay or paru when there is anything listed)
AUR_PKGS=(wallust)

# ---------------------------------------------------------------------------

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
info() { printf '\033[38;5;208m::\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!!\033[0m %s\n' "$*" >&2; }
die() {
    printf '\033[31mxx\033[0m %s\n' "$*" >&2
    exit 1
}

# Print the command; run it only when not in dry-run mode
run() {
    if $DRY_RUN; then
        printf '   [dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

usage() {
    cat << EOF
hakuna-dots installer

  --dry-run         Show what would happen without changing anything
  --skip-packages   Do not install packages, only back up and link configs
  -h, --help        Show this help
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run) DRY_RUN=true ;;
            --skip-packages) SKIP_PACKAGES=true ;;
            -h | --help)
                usage
                exit 0
                ;;
            *)
                usage
                die "Unknown option: $1"
                ;;
        esac
        shift
    done
}

check_system() {
    command -v pacman > /dev/null || die "This installer is for Arch Linux (pacman not found)."
    [[ $EUID -ne 0 ]] || die "Run it as your normal user, not as root."
}

install_packages() {
    bold "1/3  Packages"
    info "Official repositories: ${PACMAN_PKGS[*]}"
    run sudo pacman -S --needed "${PACMAN_PKGS[@]}"

    ((${#AUR_PKGS[@]})) || return 0

    local helper=""
    for candidate in yay paru; do
        if command -v "$candidate" > /dev/null; then
            helper="$candidate"
            break
        fi
    done

    if [[ -z "$helper" ]]; then
        warn "No AUR helper (yay or paru) found. Install these by hand: ${AUR_PKGS[*]}"
        return
    fi
    info "AUR with $helper: ${AUR_PKGS[*]}"
    run "$helper" -S --needed "${AUR_PKGS[@]}"
}

# Move a path into the backup folder, keeping its location relative to $HOME
backup() {
    local target="$1"
    local dest="$BACKUP_DIR/${target#"$HOME"/}"
    info "Backing up ${target/#$HOME/\~}"
    run mkdir -p "$(dirname "$dest")"
    run mv "$target" "$dest"
}

# Something is in the way unless it is missing or already a link into this repo
in_the_way() {
    local target="$1"
    [[ -e "$target" || -L "$target" ]] || return 1
    [[ -L "$target" && "$(readlink -f "$target")" == "$REPO_DIR"/* ]] && return 1
    return 0
}

backup_conflicts() {
    bold "2/3  Backup of existing configs"
    local found=false src rel

    # Whole app folders in ~/.config, single files everywhere else
    for src in "$REPO_DIR"/home/.config/*; do
        rel="${src#"$REPO_DIR"/home/}"
        if in_the_way "$HOME/$rel"; then
            backup "$HOME/$rel"
            found=true
        fi
    done
    while IFS= read -r -d '' src; do
        rel="${src#"$REPO_DIR"/home/}"
        if in_the_way "$HOME/$rel"; then
            backup "$HOME/$rel"
            found=true
        fi
    done < <(find "$REPO_DIR/home" -path "$REPO_DIR/home/.config" -prune -o -type f -print0)

    if $found; then
        info "Backups saved in ${BACKUP_DIR/#$HOME/\~}"
    else
        info "Nothing to back up."
    fi
}

link_configs() {
    bold "3/3  Linking configs with Stow"
    run mkdir -p "$HOME/.config" "$HOME/.local/bin"
    run stow --dir="$REPO_DIR" --target="$HOME" --restow home

    local local_cfg="$HOME/.config/hypr/local.lua"
    if [[ ! -e "$local_cfg" ]]; then
        info "Creating ~/.config/hypr/local.lua from the example (edit it for your monitor and keyboard)"
        run cp "$REPO_DIR/home/.config/hypr/local.lua.example" "$REPO_DIR/home/.config/hypr/local.lua"
    fi

    # Lint before each commit when working on the repo (see Makefile)
    if [[ -d "$REPO_DIR/.git" ]]; then
        info "Enabling the git hooks in .githooks/"
        run git -C "$REPO_DIR" config core.hooksPath .githooks
    fi
}

main() {
    parse_args "$@"
    check_system
    $DRY_RUN && warn "Dry run: nothing will be changed."

    if $SKIP_PACKAGES; then
        info "Skipping packages."
    else
        install_packages
    fi
    backup_conflicts
    link_configs

    bold "Done. Hakuna Matata!"
    echo "   Log out and back in to Hyprland, or run: hyprctl reload"
}

main "$@"
