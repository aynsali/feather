#!/usr/bin/env bash
# Feather installer — managed child laptop on Artix Linux (no systemd).
#
# SAFETY MODEL
#   * Dry-run is the DEFAULT. Nothing is changed unless you pass --apply.
#   * Never destructive: no recursive deletes, no formatting, no user deletion,
#     no forced symlink overwrites. Existing files are copied to a timestamped
#     backup directory before they are replaced.
#   * Idempotent-ish: safe to re-run. Packages use --needed, users are only
#     created if missing, env files are only created if missing.
#   * Interactive steps stay interactive: Tailscale login and setting the
#     child's password are left to the parent (instructions are printed).
#
# Expected project layout (other slices, referenced but not edited here):
#   ../configs/   desktop configs (sway/ waybar/ foot/ ... or a .config/ tree)
#   ../agent/     feather-agent + feather-proxy entry points
#   ../browser/   Firefox policies.json (and optionally nftables rules)
#   ../parent/    parent dashboard (runs on the parent PC, not installed here)
#   ../coding/    sandboxed coding app setup (not installed here)
# Anything missing is reported and skipped, never guessed into existence —
# except two clearly-logged fallbacks bundled in this folder (Firefox proxy
# policy and nftables rules) so a bare install still enforces the proxy.
#
# Assumed ports (keep in sync with agent/ and parent/ slices):
#   feather-proxy  127.0.0.1:3128   (child browser must go through this)
#   feather-agent  8765             (parent dashboard/API, Tailscale only)

set -eu

# --------------------------------------------------------------------------
# Defaults / options
# --------------------------------------------------------------------------
APPLY=0
PREFLIGHT_ONLY=0
CHILD_USER="${CHILD_USER:-child}"
PARENT_USER="${PARENT_USER:-}"
SEAT="${SEAT:-seatd}"            # seatd (lighter) or elogind
INIT_OVERRIDE=""
ENABLE_NFTABLES=0                # loading firewall rules needs this extra flag
SKIP_UPDATE=0
SKIP_PACKAGES=0

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIGS_DIR="$PROJECT_ROOT/configs"
AGENT_DIR="$PROJECT_ROOT/agent"
BROWSER_DIR="$PROJECT_ROOT/browser"
SERVICES_DIR="$SCRIPT_DIR/services"
BACKUP_ROOT="/root/feather-backups"
BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)"
FEATHER_ETC="/etc/feather"
FEATHER_LIB="/usr/local/lib/feather"
PROXY_USER="feather"   # browser slice: proxy runs as user "feather"
PROXY_PORT=3128
AGENT_PORT=8765
INIT="unknown"
WARNINGS=0

# --------------------------------------------------------------------------
# Small helpers
# --------------------------------------------------------------------------
step()  { printf '\n==> %s\n' "$*"; }
log()   { printf '    %s\n' "$*"; }
warn()  { printf '    WARNING: %s\n' "$*" >&2; WARNINGS=$((WARNINGS + 1)); }
die()   { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# run_cmd: the single gate for every mutating command.
run_cmd() {
    if [ "$APPLY" -eq 1 ]; then
        printf '    + %s\n' "$*"
        "$@"
    else
        printf '    [dry-run] would run: %s\n' "$*"
    fi
}

# backup_path <path>: copy an existing file/dir into the timestamped backup
# dir (preserving its full path) before anything replaces it.
backup_path() {
    _p="$1"
    if [ -e "$_p" ] || [ -L "$_p" ]; then
        run_cmd mkdir -p "$BACKUP_DIR$(dirname "$_p")"
        run_cmd cp -a "$_p" "$BACKUP_DIR$_p"
        log "backed up $_p -> $BACKUP_DIR$_p"
    fi
}

# write_file <dest> : stdin becomes the file, after backup. In dry-run the
# content is swallowed and only the intent is printed.
write_file() {
    _dest="$1"
    if [ "$APPLY" -eq 1 ]; then
        backup_path "$_dest"
        mkdir -p "$(dirname "$_dest")"
        cat > "$_dest"
        printf '    + wrote %s\n' "$_dest"
    else
        cat > /dev/null
        printf '    [dry-run] would write %s (existing file backed up first)\n' "$_dest"
    fi
}

# install_file <src> <dest> [mode]: backup dest, then copy.
install_file() {
    _src="$1"; _dest="$2"; _mode="${3:-0644}"
    if [ ! -f "$_src" ]; then
        warn "source file missing, skipping: $_src"
        return 0
    fi
    backup_path "$_dest"
    run_cmd mkdir -p "$(dirname "$_dest")"
    run_cmd cp -a "$_src" "$_dest"
    run_cmd chmod "$_mode" "$_dest"
}

# find_first <candidate...>: print first existing path, or nothing.
find_first() {
    for _c in "$@"; do
        if [ -e "$_c" ]; then
            printf '%s\n' "$_c"
            return 0
        fi
    done
    return 0
}

usage() {
    cat <<'EOF'
Feather installer for Artix Linux (OpenRC / runit / dinit / s6, no systemd)

Usage:
  ./install.sh                Dry-run (DEFAULT): print every step, change nothing
  ./install.sh --preflight    Report only: OS, init, RAM, disk, slice files present
  sudo ./install.sh --apply   Actually install (root required)

Options:
  --apply              Make changes. Without this flag NOTHING is changed.
  --dry-run            Explicit dry-run (same as no flag).
  --preflight          Print the preflight report and exit.
  --child-user NAME    Child account name (default: child, or $CHILD_USER)
  --parent-user NAME   Parent admin account; if given, SSH is restricted to
                       this user (test a second SSH session before logging out!)
  --seat seatd|elogind Seat manager for Sway (default: seatd, lighter)
  --init NAME          Force init detection: openrc|runit|dinit|s6
  --enable-nftables    Also LOAD the firewall rules now (default: install the
                       file and print load/rollback commands only)
  --skip-update        Skip 'pacman -Syu' before installing packages
  --skip-packages      Skip package installation entirely
  -h, --help           This help

Safety: existing configs are backed up to /root/feather-backups/<timestamp>/
before being replaced. This script never deletes users or files, never
formats anything, and never logs you into Tailscale (that stays interactive).
EOF
}

# --------------------------------------------------------------------------
# Init detection: /proc/1/comm first, then tool/directory presence.
# --------------------------------------------------------------------------
detect_init() {
    if [ -n "$INIT_OVERRIDE" ]; then
        INIT="$INIT_OVERRIDE"
        return 0
    fi
    _pid1=""
    if [ -r /proc/1/comm ]; then
        _pid1="$(cat /proc/1/comm 2>/dev/null || true)"
    fi
    case "$_pid1" in
        *openrc*)        INIT="openrc"; return 0 ;;
        runit)           INIT="runit";  return 0 ;;
        dinit)           INIT="dinit";  return 0 ;;
        s6*|*s6-svscan*) INIT="s6";     return 0 ;;
    esac
    # PID 1 was inconclusive (e.g. this script is being dry-run on a
    # different machine): fall back to what is installed.
    if command -v rc-status >/dev/null 2>&1; then INIT="openrc"; return 0; fi
    if command -v dinitctl  >/dev/null 2>&1; then INIT="dinit";  return 0; fi
    if command -v s6-svscan >/dev/null 2>&1; then INIT="s6";     return 0; fi
    if command -v sv        >/dev/null 2>&1 && [ -d /etc/runit ]; then
        INIT="runit"; return 0
    fi
    INIT="unknown"
}

# --------------------------------------------------------------------------
# Preflight report (read-only, always safe)
# --------------------------------------------------------------------------
preflight() {
    step "Preflight report (read-only, changes nothing)"
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        _os="$(. /etc/os-release 2>/dev/null; printf '%s' "${PRETTY_NAME:-unknown}")"
    else
        _os="unknown (no /etc/os-release)"
    fi
    log "OS:            $_os"
    log "Kernel/arch:   $(uname -srm 2>/dev/null || echo unknown)"
    log "PID 1:         $(cat /proc/1/comm 2>/dev/null || echo unknown)"
    log "Detected init: $INIT"
    log "Running as:    $(id -un 2>/dev/null || echo unknown) (uid $(id -u 2>/dev/null || echo '?'))"
    _mem_kb="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo 2>/dev/null || echo 0)"
    log "RAM:           $(( _mem_kb / 1024 )) MiB total"
    log "Disk free /:   $(df -h / 2>/dev/null | awk 'NR==2 {print $4 " free of " $2}')"
    if command -v pacman >/dev/null 2>&1; then
        log "pacman:        $(command -v pacman)"
    else
        log "pacman:        NOT FOUND (expected only when dry-running off Artix)"
    fi
    log "Child user:    $CHILD_USER ($(id "$CHILD_USER" >/dev/null 2>&1 && echo exists || echo 'does not exist yet'))"
    log "Seat manager:  $SEAT"
    log "Project root:  $PROJECT_ROOT"
    for _d in configs agent browser parent coding; do
        if [ -d "$PROJECT_ROOT/$_d" ]; then
            _n="$(find "$PROJECT_ROOT/$_d" -type f 2>/dev/null | wc -l)"
            log "Slice $_d/: present ($_n files)"
        else
            log "Slice $_d/: MISSING"
        fi
    done
    if [ "$INIT" = "unknown" ]; then
        warn "init not detected. On the Artix laptop this should be openrc, runit, dinit or s6."
        warn "Use --init NAME to force it. Service enabling is skipped while unknown."
    fi
    case "$_os" in
        *Artix*) : ;;
        *) warn "this does not look like Artix. Dry-run is fine anywhere; --apply is meant for the laptop." ;;
    esac
}

# --------------------------------------------------------------------------
# Packages
# --------------------------------------------------------------------------
package_list() {
    # Core desktop + Feather dependencies. pcmanfm chosen over thunar:
    # lighter on a 4GB/HDD machine, fewer dependencies.
    printf '%s\n' \
        sway waybar foot fuzzel mako swaybg swaylock swayidle \
        xdg-desktop-portal xdg-desktop-portal-wlr xorg-xwayland \
        polkit dbus pipewire pipewire-pulse pipewire-alsa wireplumber \
        networkmanager firefox mpv pcmanfm bubblewrap tailscale \
        openssh nftables python sudo \
        inter-font ttf-jetbrains-mono noto-fonts noto-fonts-emoji \
        brightnessctl wl-clipboard grim slurp playerctl nm-connection-editor \
        xdg-desktop-portal-gtk micro arduino-cli man-db man-pages
    # Seat manager + init-specific service packages. Artix naming pattern:
    # <daemon>-<init>, e.g. seatd-runit, elogind-openrc, dbus-dinit,
    # networkmanager-s6. One wrong name must not block the whole install,
    # so these are installed separately, one by one (see below).
    if [ "$SEAT" = "elogind" ]; then
        printf '%s\n' elogind
    else
        printf '%s\n' seatd
    fi
    if [ "$INIT" != "unknown" ]; then
        printf '%s\n' \
            "dbus-$INIT" "networkmanager-$INIT" "openssh-$INIT" \
            "nftables-$INIT" "tailscale-$INIT" "zram-init-$INIT" \
            "$SEAT-$INIT"
    fi
}

install_packages() {
    step "Packages (pacman)"
    if [ "$SKIP_PACKAGES" -eq 1 ]; then
        log "skipped (--skip-packages)"
        return 0
    fi
    if ! command -v pacman >/dev/null 2>&1; then
        if [ "$APPLY" -eq 1 ]; then
            die "pacman not found — --apply only makes sense on the Artix laptop."
        fi
        warn "pacman not found here; showing the package list only."
    fi
    if [ "$SKIP_UPDATE" -eq 0 ]; then
        log "Full system update first (partial upgrades break Arch-family systems):"
        run_cmd pacman -Syu --noconfirm
    fi
    # Split core vs init-suffixed so one bad optional name cannot fail all.
    _core=""; _init_pkgs=""
    for _p in $(package_list); do
        case "$_p" in
            *-"$INIT") _init_pkgs="$_init_pkgs $_p" ;;
            *)         _core="$_core $_p" ;;
        esac
    done
    log "Core packages:"
    # shellcheck disable=SC2086
    run_cmd pacman -S --needed --noconfirm $_core
    if [ -n "$_init_pkgs" ]; then
        log "Init service packages for '$INIT' (installed one by one; a missing"
        log "name is a warning, not a failure — check Artix repo naming):"
        for _p in $_init_pkgs; do
            if [ "$APPLY" -eq 1 ]; then
                printf '    + pacman -S --needed --noconfirm %s\n' "$_p"
                pacman -S --needed --noconfirm "$_p" \
                    || warn "package '$_p' failed (name may differ in your repos); its service may need manual setup."
            else
                printf '    [dry-run] would run: pacman -S --needed --noconfirm %s\n' "$_p"
            fi
        done
    fi
}

# --------------------------------------------------------------------------
# Users: child (no sudo/wheel, ever) + feather system user (proxy)
# --------------------------------------------------------------------------
create_users() {
    step "Users"
    # --- child ---
    if id "$CHILD_USER" >/dev/null 2>&1; then
        log "child user '$CHILD_USER' already exists; leaving account as-is."
        _groups="$(id -nG "$CHILD_USER" 2>/dev/null || true)"
        case " $_groups " in
            *" wheel "*|*" sudo "*)
                warn "'$CHILD_USER' is in wheel/sudo — a child account must not have sudo."
                warn "Remove it yourself after checking:  gpasswd -d $CHILD_USER wheel"
                ;;
        esac
    else
        _extra_groups=""
        for _g in video audio seat input; do
            if getent group "$_g" >/dev/null 2>&1; then
                _extra_groups="${_extra_groups:+$_extra_groups,}$_g"
            elif [ "$APPLY" -eq 0 ]; then
                _extra_groups="${_extra_groups:+$_extra_groups,}$_g"
            fi
        done
        log "Creating child user '$CHILD_USER' (groups: ${_extra_groups:-none}; NOT wheel/sudo)."
        if [ -n "$_extra_groups" ]; then
            run_cmd useradd -m -s /bin/bash -G "$_extra_groups" "$CHILD_USER"
        else
            run_cmd useradd -m -s /bin/bash "$CHILD_USER"
        fi
        log "No password is set by this script. Parent sets one with:  passwd $CHILD_USER"
    fi
    # --- proxy system user (nftables exempts this uid from the web block) ---
    if id "$PROXY_USER" >/dev/null 2>&1; then
        log "system user '$PROXY_USER' already exists."
    else
        _nologin="/usr/bin/nologin"
        [ -x "$_nologin" ] || _nologin="/bin/false"
        run_cmd useradd --system --no-create-home \
            --home-dir /var/lib/feather --shell "$_nologin" "$PROXY_USER"
    fi
    run_cmd mkdir -p /var/lib/feather
    if [ "$APPLY" -eq 1 ]; then
        chown "$PROXY_USER" /var/lib/feather 2>/dev/null \
            || warn "could not chown /var/lib/feather to $PROXY_USER"
    fi
}

child_home() {
    _h="$(getent passwd "$CHILD_USER" 2>/dev/null | cut -d: -f6)"
    [ -n "$_h" ] || _h="/home/$CHILD_USER"
    printf '%s\n' "$_h"
}

# --------------------------------------------------------------------------
# Desktop configs from ../configs into the child's ~/.config
# --------------------------------------------------------------------------
copy_configs() {
    step "Desktop configs ($CONFIGS_DIR -> child ~/.config)"
    _home="$(child_home)"
    if [ ! -d "$CONFIGS_DIR" ] || [ -z "$(find "$CONFIGS_DIR" -type f 2>/dev/null | head -n 1)" ]; then
        warn "no config files found in $CONFIGS_DIR yet (configs/ slice not built?). Skipping."
        return 0
    fi
    # Two accepted layouts: configs/.config/<app>/... or configs/<app>/...
    if [ -d "$CONFIGS_DIR/.config" ]; then
        _src_root="$CONFIGS_DIR/.config"
    else
        _src_root="$CONFIGS_DIR"
    fi
    run_cmd mkdir -p "$_home/.config"
    for _entry in "$_src_root"/*; do
        [ -e "$_entry" ] || continue
        _name="$(basename "$_entry")"
        case "$_name" in
            *.md|README*) log "skipping doc file $_name"; continue ;;
            wallpaper) log "skipping wallpaper/ (docs only; see configs/wallpaper/README.md)"; continue ;;
        esac
        backup_path "$_home/.config/$_name"
        run_cmd cp -a "$_entry" "$_home/.config/$_name"
    done
    # Optional home-level files the configs slice may provide.
    for _f in .bash_profile .profile; do
        if [ -f "$CONFIGS_DIR/$_f" ]; then
            install_file "$CONFIGS_DIR/$_f" "$_home/$_f" 0644
        fi
    done
    if [ "$APPLY" -eq 1 ]; then
        chown -R "$CHILD_USER" "$_home/.config" 2>/dev/null \
            || warn "could not chown $_home/.config to $CHILD_USER"
    else
        log "[dry-run] would chown -R $CHILD_USER $_home/.config"
    fi
    ensure_sway_autostart "$_home"
}

# Start Sway automatically on tty1 login, unless configs already handle it.
ensure_sway_autostart() {
    _home="$1"
    _profile="$_home/.bash_profile"
    if [ -f "$_profile" ] && grep -q 'sway' "$_profile" 2>/dev/null; then
        log "$_profile already mentions sway; leaving autostart to configs/."
        return 0
    fi
    log "Adding tty1 Sway autostart block to $_profile (backed up first)."
    if [ "$APPLY" -eq 1 ]; then
        backup_path "$_profile"
        {
            printf '\n# --- Feather: start Sway on tty1 ---\n'
            printf 'export XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=sway\n'
            printf 'export MOZ_ENABLE_WAYLAND=1 QT_QPA_PLATFORM=wayland SDL_VIDEODRIVER=wayland\n'
            printf 'pgrep -x pipewire >/dev/null || pipewire &\n'
            printf 'pgrep -x wireplumber >/dev/null || wireplumber &\n'
            printf 'pgrep -x pipewire-pulse >/dev/null || pipewire-pulse &\n'
            printf 'if [ -z "${WAYLAND_DISPLAY:-}" ] && [ "$(tty)" = "/dev/tty1" ]; then\n'
            printf '    exec sway\n'
            printf 'fi\n'
        } >> "$_profile"
        chown "$CHILD_USER" "$_profile" 2>/dev/null || true
    else
        log "[dry-run] would append tty1 'exec sway' block to $_profile"
    fi
}

# --------------------------------------------------------------------------
# Agent + proxy binaries/wrappers + env files
# --------------------------------------------------------------------------
# install_entrypoint <label> <wrapper-path> <candidate...>
# Copies the owning slice tree to $FEATHER_LIB/<label>/ and writes a wrapper.
install_entrypoint() {
    _label="$1"; _wrapper="$2"; shift 2
    _entry="$(find_first "$@")"
    if [ -z "$_entry" ]; then
        warn "$_label entry point not found (looked in: $*). Service file will"
        warn "still be installed, but it will not start until the slice is built."
        return 1
    fi
    _entry_dir="$(dirname "$_entry")"
    _entry_name="$(basename "$_entry")"
    log "$_label entry point: $_entry"
    backup_path "$FEATHER_LIB/$_label"
    run_cmd mkdir -p "$FEATHER_LIB/$_label"
    # Copy the whole slice dir so imports/assets next to the entry point work.
    if [ "$APPLY" -eq 1 ]; then
        cp -a "$_entry_dir"/. "$FEATHER_LIB/$_label"/
        printf '    + copied %s/. -> %s/\n' "$_entry_dir" "$FEATHER_LIB/$_label"
    else
        printf '    [dry-run] would copy %s/. -> %s/\n' "$_entry_dir" "$FEATHER_LIB/$_label"
    fi
    case "$_entry_name" in
        *.py) _exec_line="exec python3 \"$FEATHER_LIB/$_label/$_entry_name\" \"\$@\"" ;;
        *)    _exec_line="exec \"$FEATHER_LIB/$_label/$_entry_name\" \"\$@\"" ;;
    esac
    write_file "$_wrapper" <<EOF
#!/bin/sh
# Feather $_label wrapper (generated by install.sh)
$_exec_line
EOF
    run_cmd chmod 0755 "$_wrapper"
    return 0
}

# Child-facing apps: sandboxed Code launcher (root-owned so the child
# cannot edit the sandbox away), Videos launcher, Arduino udev rules,
# starter projects. Stage unlocks stay parent-controlled (dashboard
# coding_stage + /etc/feather/code-arduino-approved flag at Stage 3).
install_child_apps() {
    step "Child apps (Code sandbox, Videos, Arduino rules)"
    _home="$(child_home)"
    install_file "$PROJECT_ROOT/coding/sandbox/feather-code.sh" \
        /usr/local/bin/feather-code 0755
    install_file "$PROJECT_ROOT/coding/feather-code.desktop" \
        /usr/share/applications/feather-code.desktop 0644
    install_file "$PROJECT_ROOT/parent/video/child/feather-videos.sh" \
        /usr/local/bin/feather-videos 0755
    install_file "$PROJECT_ROOT/parent/video/child/mpv.conf" \
        "$_home/.config/mpv/mpv.conf" 0644
    install_file "$PROJECT_ROOT/coding/arduino/99-feather-arduino.rules" \
        /etc/udev/rules.d/99-feather-arduino.rules 0644
    run_cmd mkdir -p "$_home/Code" "$_home/Videos" "$_home/Pictures"
    if [ -d "$PROJECT_ROOT/coding/python" ]; then
        log "Starter projects -> $_home/Code/ (only files that do not exist yet)"
        if [ "$APPLY" -eq 1 ]; then
            cp -an "$PROJECT_ROOT/coding/python" "$_home/Code/" 2>/dev/null || true
            cp -an "$PROJECT_ROOT/coding/arduino" "$_home/Code/" 2>/dev/null || true
            cp -an "$PROJECT_ROOT/coding/projects" "$_home/Code/" 2>/dev/null || true
            cp -an "$PROJECT_ROOT/coding/ROADMAP.md" "$_home/Code/" 2>/dev/null || true
        else
            log "[dry-run] would copy coding/{python,arduino,projects,ROADMAP.md} into $_home/Code/ (no overwrite)"
        fi
    fi
    if [ "$APPLY" -eq 1 ]; then
        chown -R "$CHILD_USER" "$_home/Code" "$_home/Videos" \
            "$_home/Pictures" "$_home/.config/mpv" 2>/dev/null || true
        # Arduino serial access group (rules grant uucp 0660).
        if getent group uucp >/dev/null 2>&1; then
            usermod -aG uucp "$CHILD_USER" 2>/dev/null \
                || warn "could not add $CHILD_USER to uucp group"
        fi
    else
        log "[dry-run] would chown Code/Videos/Pictures to $CHILD_USER and add $CHILD_USER to uucp"
    fi
}

install_agent_proxy() {
    step "Feather agent + proxy ($AGENT_DIR, $BROWSER_DIR)"
    run_cmd mkdir -p "$FEATHER_ETC" "$FEATHER_LIB"
    AGENT_OK=0; PROXY_OK=0
    if install_entrypoint agent /usr/local/bin/feather-agent \
        "$AGENT_DIR/feather-agent" "$AGENT_DIR/feather_agent.py" \
        "$AGENT_DIR/agent.py" "$AGENT_DIR/main.py"; then
        AGENT_OK=1
    fi
    if install_entrypoint proxy /usr/local/bin/feather-proxy \
        "$BROWSER_DIR/proxy/feather_proxy.py" \
        "$AGENT_DIR/feather-proxy" "$AGENT_DIR/feather_proxy.py" \
        "$AGENT_DIR/proxy.py" "$BROWSER_DIR/feather-proxy" \
        "$BROWSER_DIR/proxy.py"; then
        PROXY_OK=1
    fi
    # Policy file: the single source of truth (apps, websites, schedule,
    # API token). Created once from the agent slice example, with a fresh
    # random token and this machine's child uid/user substituted. Never
    # overwritten on re-run — parent edits and dashboard changes win.
    # Mode 0640 root:feather: the proxy (user feather) must read the
    # website allowlist from it; the child cannot read it at all.
    _token=""
    if [ -f "$FEATHER_ETC/policy.json" ]; then
        log "$FEATHER_ETC/policy.json exists; not touching it."
    elif [ -f "$AGENT_DIR/policy.example.json" ]; then
        if [ "$APPLY" -eq 1 ]; then
            _token="$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')"
            _child_uid="$(id -u "$CHILD_USER")"
            backup_path "$FEATHER_ETC/policy.json"
            mkdir -p "$FEATHER_ETC"
            sed -e "s/CHANGE-ME-long-random-token/$_token/" \
                -e "s/\"child_uid\": 1001/\"child_uid\": $_child_uid/" \
                -e "s/\"child_user\": \"child\"/\"child_user\": \"$CHILD_USER\"/" \
                "$AGENT_DIR/policy.example.json" > "$FEATHER_ETC/policy.json"
            chown "root:$PROXY_USER" "$FEATHER_ETC/policy.json" 2>/dev/null || true
            chmod 0640 "$FEATHER_ETC/policy.json"
            printf '    + wrote %s/policy.json (random API token generated, child_uid=%s)\n' \
                "$FEATHER_ETC" "$_child_uid"
            log "The token is inside policy.json; the parent dashboard asks for it."
            log "Watchdog starts in DRY-RUN (example default). Read agent/README.md"
            log "before setting watchdog_dry_run to false."
        else
            log "[dry-run] would write $FEATHER_ETC/policy.json from agent/policy.example.json"
            log "          (random token generated, child_uid/child_user substituted, mode 0640)"
        fi
    else
        warn "agent/policy.example.json not found; no policy.json installed."
        warn "The agent and proxy will not start without $FEATHER_ETC/policy.json."
    fi
    # Env files: created once, never overwritten on re-run.
    if [ -f "$FEATHER_ETC/agent.env" ]; then
        log "$FEATHER_ETC/agent.env exists; not touching it."
    else
        write_file "$FEATHER_ETC/agent.env" <<EOF
# Feather agent environment. SWAYSOCK: point at the child's Sway socket
# if focus tracking does not find it (see agent/README.md).
FEATHER_CHILD_USER=$CHILD_USER
EOF
        run_cmd chmod 0600 "$FEATHER_ETC/agent.env"
    fi
    if [ -f "$FEATHER_ETC/proxy.env" ]; then
        log "$FEATHER_ETC/proxy.env exists; not touching it."
    elif [ "$APPLY" -eq 1 ] && [ -z "$_token" ]; then
        warn "policy.json already existed, so its token is unknown here."
        warn "Create $FEATHER_ETC/proxy.env yourself with:"
        warn "  FEATHER_AGENT_TOKEN=<token from policy.json>"
        warn "(without it the proxy still filters, it just cannot report visits)"
    else
        write_file "$FEATHER_ETC/proxy.env" <<EOF
# Feather proxy environment: token for reporting visits to the agent.
FEATHER_AGENT_TOKEN=$_token
EOF
        if [ "$APPLY" -eq 1 ]; then
            chown "root:$PROXY_USER" "$FEATHER_ETC/proxy.env" 2>/dev/null || true
        fi
        run_cmd chmod 0640 "$FEATHER_ETC/proxy.env"
    fi
    if [ "$APPLY" -eq 1 ]; then
        chown "root:$PROXY_USER" "$FEATHER_ETC" 2>/dev/null || true
        chmod 0750 "$FEATHER_ETC"
    else
        log "[dry-run] would set $FEATHER_ETC to root:$PROXY_USER mode 0750"
    fi
}

# --------------------------------------------------------------------------
# Services per init
# --------------------------------------------------------------------------
# service_exists <name>: is a service of this name already installed?
service_exists() {
    case "$INIT" in
        openrc) [ -e "/etc/init.d/$1" ] ;;
        runit)  [ -e "/etc/runit/sv/$1" ] ;;
        dinit)  [ -e "/etc/dinit.d/$1" ] ;;
        s6)     [ -e "/etc/s6/sv/$1" ] ;;
        *)      return 1 ;;
    esac
}

# enable_service <label> <candidate-name...>: enable first candidate that
# exists; warn (not fail) if none do.
enable_service() {
    _label="$1"; shift
    if [ "$INIT" = "unknown" ]; then
        log "init unknown: cannot enable $_label automatically."
        return 0
    fi
    for _name in "$@"; do
        if service_exists "$_name"; then
            case "$INIT" in
                openrc) run_cmd rc-update add "$_name" default ;;
                runit)
                    _link="/etc/runit/runsvdir/default/$_name"
                    if [ -e "$_link" ] || [ -L "$_link" ]; then
                        log "runit: $_name already enabled."
                    else
                        run_cmd mkdir -p /etc/runit/runsvdir/default
                        run_cmd ln -s "/etc/runit/sv/$_name" "$_link"
                    fi
                    ;;
                dinit) run_cmd dinitctl enable "$_name" ;;
                s6)
                    log "s6: $_name copied to /etc/s6/sv/$_name."
                    log "    Artix s6 uses a compiled service DB; enable it with:"
                    log "      s6-db-reload   (then reboot, or see services/s6/README.md)"
                    ;;
            esac
            return 0
        fi
    done
    if [ "$APPLY" -eq 0 ]; then
        log "[dry-run] would enable $_label (first existing of: $*) for $INIT"
    else
        warn "no service file found for $_label (tried: $*). Enable it manually."
    fi
}

install_one_service() {
    _name="$1"
    case "$INIT" in
        openrc)
            install_file "$SERVICES_DIR/openrc/$_name" "/etc/init.d/$_name" 0755 ;;
        runit)
            backup_path "/etc/runit/sv/$_name"
            run_cmd mkdir -p "/etc/runit/sv/$_name"
            install_file "$SERVICES_DIR/runit/$_name/run" "/etc/runit/sv/$_name/run" 0755
            ;;
        dinit)
            install_file "$SERVICES_DIR/dinit/$_name" "/etc/dinit.d/$_name" 0644 ;;
        s6)
            backup_path "/etc/s6/sv/$_name"
            run_cmd mkdir -p "/etc/s6/sv/$_name"
            install_file "$SERVICES_DIR/s6/$_name/run" "/etc/s6/sv/$_name/run" 0755
            install_file "$SERVICES_DIR/s6/$_name/type" "/etc/s6/sv/$_name/type" 0644
            ;;
        *)
            log "init unknown: service files for $_name are in $SERVICES_DIR/<init>/"
            ;;
    esac
}

install_services() {
    step "Services (init: $INIT)"
    if [ "$INIT" = "unknown" ]; then
        warn "init unknown — skipping service installation/enabling."
        warn "Re-run on the laptop, or force with --init openrc|runit|dinit|s6."
        return 0
    fi
    # Feather's own services.
    install_one_service feather-agent
    install_one_service feather-proxy
    # tailscaled: prefer the package's own service file if it shipped one.
    if service_exists tailscaled || service_exists tailscale; then
        log "tailscale service already provided by package; keeping it."
    else
        install_one_service tailscaled
    fi
    # Enable everything. Candidate names cover Artix packaging variations.
    enable_service dbus dbus
    if [ "$SEAT" = "elogind" ]; then
        enable_service elogind elogind
    else
        enable_service seatd seatd
    fi
    enable_service NetworkManager NetworkManager networkmanager
    enable_service sshd sshd openssh
    enable_service tailscaled tailscaled tailscale
    enable_service feather-agent feather-agent
    enable_service feather-proxy feather-proxy
    log "Services start on next boot. To start now, use your init's tool"
    log "(rc-service / sv up / dinitctl start) — see GUIDE.md."
}

# --------------------------------------------------------------------------
# zram: compressed RAM swap, essential on 4GB + HDD
# --------------------------------------------------------------------------
configure_zram() {
    step "zram (compressed swap)"
    _mem_kb="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo 2>/dev/null || echo 4194304)"
    _zram_mb=$(( _mem_kb / 1024 / 2 ))
    [ "$_zram_mb" -gt 2048 ] && _zram_mb=2048
    [ "$_zram_mb" -lt 512 ]  && _zram_mb=512
    log "zram size: ${_zram_mb}MiB (half of RAM, capped at 2GiB)"
    write_file /etc/modprobe.d/feather-zram.conf <<'EOF'
options zram num_devices=1
EOF
    write_file /etc/udev/rules.d/99-feather-zram.rules <<EOF
KERNEL=="zram0", ATTR{disksize}="${_zram_mb}M", RUN+="/usr/bin/mkswap /dev/zram0"
EOF
    write_file /etc/sysctl.d/99-feather-zram.conf <<'EOF'
# Prefer compressed RAM swap over the slow HDD.
vm.swappiness = 100
vm.page-cluster = 0
EOF
    # Load the module at boot, whichever mechanism this init uses.
    write_file /etc/modules-load.d/feather.conf <<'EOF'
zram
EOF
    if [ -f /etc/conf.d/modules ]; then
        log "OpenRC /etc/conf.d/modules exists: add 'zram' to its modules list"
        log "if zram is not active after reboot (check: zramctl; swapon --show)."
    fi
    enable_service zram-init zram-init zram
    log "After reboot verify with:  zramctl   and   swapon --show"
    log "If zram0 has no swap, run once as root:  mkswap /dev/zram0 && swapon /dev/zram0"
}

# --------------------------------------------------------------------------
# NetworkManager polkit: child may JOIN wifi, may not change system settings
# --------------------------------------------------------------------------
configure_nm_polkit() {
    step "NetworkManager polkit rule (child can join WiFi, nothing more)"
    _src="$SCRIPT_DIR/polkit/49-feather-child-wifi.rules"
    if [ -f "$_src" ]; then
        if [ "$APPLY" -eq 1 ]; then
            backup_path /etc/polkit-1/rules.d/49-feather-child-wifi.rules
            mkdir -p /etc/polkit-1/rules.d
            sed "s/__CHILD_USER__/$CHILD_USER/g" "$_src" \
                > /etc/polkit-1/rules.d/49-feather-child-wifi.rules
            printf '    + wrote /etc/polkit-1/rules.d/49-feather-child-wifi.rules (user: %s)\n' "$CHILD_USER"
        else
            log "[dry-run] would write /etc/polkit-1/rules.d/49-feather-child-wifi.rules"
            log "          from $_src with child user '$CHILD_USER' substituted"
        fi
    else
        warn "polkit rule template missing: $_src"
    fi
    log "Effect: '$CHILD_USER' can connect to WiFi (incl. password networks and"
    log "captive portals) but cannot edit system connections or hostname."
}

# --------------------------------------------------------------------------
# Firefox policies (browser/ slice owns the real file; fallback is minimal)
# --------------------------------------------------------------------------
install_firefox_policies() {
    step "Firefox policies"
    _src="$(find_first \
        "$BROWSER_DIR/policies.json" \
        "$BROWSER_DIR/firefox/policies.json" \
        "$BROWSER_DIR/distribution/policies.json")"
    if [ -n "$_src" ]; then
        log "using browser slice policies: $_src"
    elif [ -f "$SCRIPT_DIR/firefox/policies.json" ]; then
        _src="$SCRIPT_DIR/firefox/policies.json"
        warn "browser/ policies.json not found; using minimal fallback"
        warn "(proxy locked to 127.0.0.1:$PROXY_PORT + telemetry off). Replace"
        warn "with the browser slice version when it exists."
    else
        warn "no Firefox policies found anywhere; skipping. The browser will"
        warn "NOT be forced through the proxy until policies are installed."
        return 0
    fi
    install_file "$_src" /etc/firefox/policies/policies.json 0644
    log "Verify in Firefox as child: about:policies should list the proxy policy."
}

# --------------------------------------------------------------------------
# nftables: install file always (with --apply); LOAD only with extra flag
# --------------------------------------------------------------------------
install_nftables() {
    step "nftables firewall rules"
    cat <<'EOF'
    *****************************************************************
    * WARNING: firewall rules can lock you out of SSH if they are   *
    * wrong. This step only COPIES the rules file. Loading it needs *
    * the extra --enable-nftables flag, and you should test from a  *
    * local keyboard first, keeping a root shell open.              *
    * Rollback (local console):                                     *
    *   nft delete table inet feather                               *
    *   nft delete table inet feather_input                         *
    * Old rules are in the timestamped backup dir (see end output). *
    *****************************************************************
EOF
    _src="$(find_first \
        "$BROWSER_DIR/nftables/feather.nft" \
        "$AGENT_DIR/nftables.conf" "$AGENT_DIR/feather.nft" \
        "$BROWSER_DIR/nftables.conf" "$CONFIGS_DIR/nftables.conf")"
    if [ -n "$_src" ]; then
        # Browser slice egress rules (child uid only) + our inbound table.
        # The slice file has a placeholder child_uid define; substitute
        # this machine's real uid or the rules govern the wrong user.
        log "using egress rules from: $_src"
        log "appending inbound table: $SCRIPT_DIR/nftables/feather-input.nft"
        if [ "$APPLY" -eq 1 ]; then
            _child_uid="$(id -u "$CHILD_USER")"
            backup_path "$FEATHER_ETC/nftables.conf"
            mkdir -p "$FEATHER_ETC"
            {
                printf 'table inet feather\ndelete table inet feather\n\n'
                sed "s/^define child_uid.*/define child_uid = $_child_uid/" "$_src"
                printf '\n'
                cat "$SCRIPT_DIR/nftables/feather-input.nft"
            } > "$FEATHER_ETC/nftables.conf"
            chmod 0644 "$FEATHER_ETC/nftables.conf"
            printf '    + wrote %s/nftables.conf (child_uid=%s)\n' \
                "$FEATHER_ETC" "$_child_uid"
        else
            log "[dry-run] would write $FEATHER_ETC/nftables.conf from $_src"
            log "          with child_uid set to $CHILD_USER's uid, plus inbound table"
        fi
    elif [ -f "$SCRIPT_DIR/nftables/feather.nft" ]; then
        warn "no nftables rules in browser//agent//configs/; using bundled"
        warn "fallback (child direct web blocked, SSH+agent only via"
        warn "tailscale0). Read it before loading: $SCRIPT_DIR/nftables/feather.nft"
        if [ "$APPLY" -eq 1 ]; then
            backup_path "$FEATHER_ETC/nftables.conf"
            mkdir -p "$FEATHER_ETC"
            sed "s/__CHILD_USER__/$CHILD_USER/g; s/__PROXY_USER__/$PROXY_USER/g" \
                "$SCRIPT_DIR/nftables/feather.nft" > "$FEATHER_ETC/nftables.conf"
            printf '    + wrote %s/nftables.conf (child=%s proxy=%s)\n' \
                "$FEATHER_ETC" "$CHILD_USER" "$PROXY_USER"
        else
            log "[dry-run] would write $FEATHER_ETC/nftables.conf from bundled fallback"
        fi
    else
        warn "no nftables rules found; skipping."
        return 0
    fi
    # Boot persistence: Artix nftables service loads /etc/nftables.conf.
    if [ "$APPLY" -eq 1 ]; then
        backup_path /etc/nftables.conf
        cp -a "$FEATHER_ETC/nftables.conf" /etc/nftables.conf
        printf '    + copied to /etc/nftables.conf for boot-time loading\n'
    else
        log "[dry-run] would also copy rules to /etc/nftables.conf (backed up first)"
    fi
    enable_service nftables nftables
    if [ "$ENABLE_NFTABLES" -eq 1 ]; then
        log "Checking syntax, then loading rules NOW (--enable-nftables given):"
        run_cmd nft -c -f "$FEATHER_ETC/nftables.conf"
        run_cmd nft -f "$FEATHER_ETC/nftables.conf"
        log "Loaded. Rollback: nft delete table inet feather; nft delete table inet feather_input"
    else
        log "Rules NOT loaded now. Test manually from the laptop keyboard:"
        log "  nft -c -f $FEATHER_ETC/nftables.conf   # syntax check"
        log "  nft -f $FEATHER_ETC/nftables.conf      # load"
        log "  nft delete table inet feather          # rollback (both tables)"
        log "  nft delete table inet feather_input"
    fi
}

# --------------------------------------------------------------------------
# DNS: the browser slice nftables rules allow the child DNS to ONE resolver
# (1.1.1.3, family-filtered) only. resolv.conf must point at the same
# resolver or name lookups break when the rules load. NetworkManager is
# told not to overwrite resolv.conf on each WiFi join.
# --------------------------------------------------------------------------
configure_dns() {
    step "DNS resolver (must match nftables dns_server)"
    write_file /etc/NetworkManager/conf.d/feather-dns.conf <<'EOF'
[main]
dns=none
EOF
    write_file /etc/resolv.conf <<'EOF'
# Feather: pinned resolver. The nftables child-egress rules allow DNS
# to this server only (see browser/nftables/feather.nft dns_server).
# If you change one, change the other.
nameserver 1.1.1.3
EOF
    log "Trade-off: router-local names (e.g. printer.local via router DNS)"
    log "will not resolve. Captive portals may need the portal steps in"
    log "GUIDE.md troubleshooting."
}

# --------------------------------------------------------------------------
# SSH restriction (only if parent user named; never guess an account)
# --------------------------------------------------------------------------
configure_ssh() {
    step "SSH"
    if [ -z "$PARENT_USER" ]; then
        log "No --parent-user given: sshd config left untouched."
        log "Recommended: re-run with --parent-user <your-admin-account>, and"
        log "add your SSH public key to that account's ~/.ssh/authorized_keys."
        return 0
    fi
    if ! id "$PARENT_USER" >/dev/null 2>&1 && [ "$APPLY" -eq 1 ]; then
        warn "parent user '$PARENT_USER' does not exist; skipping SSH restriction"
        warn "(writing AllowUsers for a missing user would lock everyone out)."
        return 0
    fi
    write_file /etc/ssh/sshd_config.d/feather.conf <<EOF
# Feather: only the parent admin may SSH in. Child account cannot.
AllowUsers $PARENT_USER
PermitRootLogin no
EOF
    log "IMPORTANT: keep this session open, open a SECOND SSH session as"
    log "'$PARENT_USER' to prove login still works, only then log out."
    log "Restart sshd to apply (name varies): rc-service sshd restart /"
    log "sv restart sshd / dinitctl restart sshd."
}

# --------------------------------------------------------------------------
# Tailscale: daemon enabled by services step; login stays interactive
# --------------------------------------------------------------------------
tailscale_instructions() {
    step "Tailscale (manual login — script does not do this)"
    cat <<EOF
    The tailscaled daemon is installed and enabled, but joining your
    tailnet needs YOUR login, so run this yourself on the laptop:

        sudo tailscale up --ssh=false --hostname=feather-laptop

    Open the printed URL, sign in, and approve the device. Then on your
    own PC: install Tailscale, sign in to the SAME account, and check:

        tailscale status        # feather-laptop should appear
        ssh $PARENT_USER@feather-laptop   # (or the 100.x.y.z address)

    In the Tailscale admin console, set an ACL so only your devices can
    reach feather-laptop ports 22 and $AGENT_PORT. See GUIDE.md step 6.

    Then point the agent at the tailnet: it binds 127.0.0.1 by default,
    so set "bind" in /etc/feather/policy.json to the laptop's 100.x.y.z
    Tailscale address and restart feather-agent. The dashboard also
    needs the API token from policy.json.
EOF
}

# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------
main() {
    while [ $# -gt 0 ]; do
        case "$1" in
            --apply)           APPLY=1 ;;
            --dry-run)         APPLY=0 ;;
            --preflight)       PREFLIGHT_ONLY=1 ;;
            --child-user)      shift; CHILD_USER="${1:?--child-user needs a name}" ;;
            --parent-user)     shift; PARENT_USER="${1:?--parent-user needs a name}" ;;
            --seat)            shift; SEAT="${1:?--seat needs seatd or elogind}" ;;
            --init)            shift; INIT_OVERRIDE="${1:?--init needs a name}" ;;
            --enable-nftables) ENABLE_NFTABLES=1 ;;
            --skip-update)     SKIP_UPDATE=1 ;;
            --skip-packages)   SKIP_PACKAGES=1 ;;
            -h|--help)         usage; exit 0 ;;
            *) printf 'Unknown option: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
        esac
        shift
    done

    case "$SEAT" in
        seatd|elogind) : ;;
        *) die "--seat must be 'seatd' or 'elogind' (got '$SEAT')" ;;
    esac
    case "$INIT_OVERRIDE" in
        ""|openrc|runit|dinit|s6) : ;;
        *) die "--init must be openrc, runit, dinit or s6 (got '$INIT_OVERRIDE')" ;;
    esac
    case "$CHILD_USER" in
        *[!a-z0-9_-]*|"") die "invalid child user name: '$CHILD_USER'" ;;
    esac

    detect_init

    if [ "$PREFLIGHT_ONLY" -eq 1 ]; then
        preflight
        exit 0
    fi

    if [ "$APPLY" -eq 1 ]; then
        [ "$(id -u)" -eq 0 ] || die "--apply needs root. Re-run with sudo."
        printf 'Feather installer: APPLY mode (init=%s, child=%s, seat=%s)\n' \
            "$INIT" "$CHILD_USER" "$SEAT"
        printf 'Backups of anything replaced go to: %s\n' "$BACKUP_DIR"
    else
        printf 'Feather installer: DRY-RUN (default). Nothing will be changed.\n'
        printf 'Re-run with sudo and --apply on the laptop to install.\n'
    fi

    preflight
    install_packages
    create_users
    copy_configs
    install_child_apps
    install_agent_proxy
    install_services
    configure_zram
    configure_nm_polkit
    install_firefox_policies
    install_nftables
    configure_dns
    configure_ssh
    tailscale_instructions

    step "Done"
    if [ "$APPLY" -eq 1 ]; then
        log "Backups: $BACKUP_DIR"
        log "Next: set the child password (passwd $CHILD_USER), run the"
        log "Tailscale login above, reboot, and work through the verification"
        log "checklist in GUIDE.md."
    else
        log "Dry-run complete: no files were changed, no packages installed."
    fi
    if [ "$WARNINGS" -gt 0 ]; then
        log "$WARNINGS warning(s) above — read them before applying."
    fi
}

main "$@"
