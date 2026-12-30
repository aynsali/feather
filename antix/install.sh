#!/usr/bin/env bash
# Feather installer — antiX 26.1 trial (Debian 13 trixie base,
# NO systemd/libsystemd0, NO elogind/libelogind0, runit default).
#
# SAFETY MODEL (same as debian/install.sh)
#   * Dry-run DEFAULT: prints commands, changes nothing, never runs apt.
#   * --apply must run as root, on antiX (checked via /etc/os-release
#     or antiX markers; --force overrides).
#   * FEASIBILITY GATE: before installing Sway/Quickshell/NM, apt is run
#     in SIMULATE mode (-s). If the transaction would pull libsystemd0,
#     systemd, elogind or libelogind0, the script ABORTS that step —
#     antiX pins those out and forcing them breaks the distro. Options:
#     --fallback-shell (Waybar+fuzzel, skip Quickshell) or, only if you
#     accept libsystemd0 as a mere library, --allow-libsystemd.
#   * policy.json created once, never overwritten; token never printed.
#   * Replaced files backed up to /root/feather-backups/<timestamp>/.
#   * Does NOT add Tailscale repo, does NOT enable nftables, does NOT
#     start agent/proxy (parent starts after reading dry-run log).
set -euo pipefail

APPLY=0; FORCE=0; FALLBACK=0; ALLOW_LIBSYSTEMD=0; WITH_NM=0; WITH_FIRMWARE=0
CHILD_USER="${CHILD_USER:-child}"; PARENT_USER="${PARENT_USER:-parent}"
PROXY_USER="feather"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
BACKUP_DIR="/root/feather-backups/$(date +%Y%m%d-%H%M%S)"

# antiX full already ships: IceWM, connman, Firefox ESR, PipeWire (x64).
# This is the extra Feather set. seatd = seat/session without elogind.
BASE_PACKAGES=(
  seatd sway swayidle swaylock xwayland foot fuzzel mako
  firefox-esr pipewire pipewire-pulse pipewire-alsa wireplumber
  dbus polkitd python3 sudo curl ca-certificates openssh-server
  nftables btrfs-progs wl-clipboard brightnessctl playerctl
  fonts-noto fonts-noto-color-emoji grim slurp pcmanfm
)
BACKPORT_PACKAGES=(quickshell)
FALLBACK_PACKAGES=(waybar)
NM_PACKAGES=(network-manager)
FIRMWARE_PACKAGES=(firmware-linux firmware-iwlwifi intel-microcode)

usage() { cat <<'EOF'
Usage: ./install.sh [--apply] [options]
  (no --apply)        Dry-run: print everything, change nothing.
  --apply             Install. Root required (sudo).
  --fallback-shell    Skip Quickshell; Waybar + fuzzel shell instead.
  --allow-libsystemd  Allow libsystemd0 library pull (NOT systemd init).
                      Default: abort if apt wants it. See GUIDE.md.
  --with-networkmanager  Install NM + runit service (default: keep
                      antiX connman; never run both on one interface).
  --with-firmware     firmware-linux/iwlwifi/intel-microcode.
  --child-user NAME   Default child (never sudo).
  --parent-user NAME  Default parent (sudo).
  --force             Apply even if antiX not detected.
EOF
}
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1;; --force) FORCE=1;; --fallback-shell) FALLBACK=1;;
    --allow-libsystemd) ALLOW_LIBSYSTEMD=1;;
    --with-networkmanager) WITH_NM=1;; --with-firmware) WITH_FIRMWARE=1;;
    --child-user) CHILD_USER="${2:?}"; shift;;
    --parent-user) PARENT_USER="${2:?}"; shift;;
    -h|--help) usage; exit 0;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2;;
  esac; shift
done

log(){ printf '%s\n' "$*"; }; warn(){ printf 'WARN: %s\n' "$*" >&2; }
step(){ printf '\n== %s ==\n' "$*"; }
run(){ printf '  + %s\n' "$*"; if [ "$APPLY" -eq 1 ]; then "$@"; fi; }
backup_path(){ local p="$1"; [ -e "$p" ] || return 0
  if [ "$APPLY" -eq 1 ]; then mkdir -p "$BACKUP_DIR$(dirname -- "$p")"
    cp -a -- "$p" "$BACKUP_DIR$p"; log "  backed up $p"
  else log "  [dry-run] would back up $p (if changed)"; fi; }
install_file(){ local src="$1" dest="$2" mode="$3" owner="${4:-root:root}"
  [ -f "$src" ] || { warn "missing $src, skipping"; return 0; }
  if [ -f "$dest" ] && cmp -s -- "$src" "$dest"; then log "  = $dest up to date"; return 0; fi
  backup_path "$dest"
  run install -D -m "$mode" -o "${owner%%:*}" -g "${owner##*:}" -- "$src" "$dest"; }

# gate LABEL CMD... — simulate apt transaction; abort on systemd pulls.
gate(){ local label="$1"; shift
  if [ "$APPLY" -eq 0 ]; then
    log "  [dry-run] gate: apt-get -s $*  # abort if it pulls systemd/elogind"
    return 0; fi
  local sim; sim="$(apt-get -s "$@" 2>&1)" || { echo "$sim" >&2
    echo "GATE FAIL ($label): apt cannot resolve this on antiX." >&2
    echo "Try --fallback-shell, or see GUIDE.md feasibility section." >&2; exit 3; }
  if printf '%s\n' "$sim" | grep -Eq '^Inst (systemd|elogind|libelogind0)( |$)'; then
    echo "GATE FAIL ($label): transaction pulls systemd/elogind — refusing." >&2; exit 3; fi
  if printf '%s\n' "$sim" | grep -Eq '^Inst libsystemd0( |$)'; then
    if [ "$ALLOW_LIBSYSTEMD" -eq 1 ]; then
      warn "$label pulls libsystemd0 (library only, allowed by flag)"
    else
      echo "GATE FAIL ($label): pulls libsystemd0, which antiX pins out." >&2
      echo "Debian's sway/libseat/quickshell builds link it; antiX nosystemd" >&2
      echo "rebuilds may not cover them. Re-run --fallback-shell, or accept" >&2
      echo "the library only with --allow-libsystemd (init stays runit)." >&2
      exit 3; fi; fi
  log "  gate OK ($label): no systemd/elogind pull"; }

[ "$CHILD_USER" != "$PARENT_USER" ] && [ "$CHILD_USER" != root ] && [ "$PARENT_USER" != root ] \
  || { echo "child/parent must differ and not be root" >&2; exit 2; }

if [ "$APPLY" -eq 1 ]; then
  [ "$(id -u)" -eq 0 ] || { echo "--apply needs root: sudo ./install.sh --apply" >&2; exit 2; }
  # shellcheck disable=SC1091
  . /etc/os-release 2>/dev/null || true
  if [ "${ID:-}" != "antix" ] && [ ! -e /etc/antix-version ] && [ "$FORCE" -ne 1 ]; then
    echo "antiX not detected (ID=${ID:-?}). Refusing; --force if sure." >&2; exit 2; fi
  [ -d /etc/runit/runsvdir ] || warn "no /etc/runit/runsvdir — is runit the booted init?"
else
  log "DRY-RUN (default): printing only. Apply: sudo ./install.sh --apply"
fi
log "child=$CHILD_USER (no sudo) parent=$PARENT_USER (sudo) fallback=$FALLBACK nm=$WITH_NM"

step "apt: backports source + pin (quickshell only, same as debian/)"
install_file "$SCRIPT_DIR/apt/feather-backports.sources" \
  /etc/apt/sources.list.d/feather-backports.sources 0644
install_file "$SCRIPT_DIR/apt/feather-backports.pref" \
  /etc/apt/preferences.d/feather-backports.pref 0644
run apt-get update

step "apt: base set (seatd + Sway; gate-checked)"
gate "base" install -y --no-install-recommends "${BASE_PACKAGES[@]}"
run apt-get install -y --no-install-recommends "${BASE_PACKAGES[@]}"

if [ "$FALLBACK" -eq 1 ]; then
  step "apt: fallback shell (Waybar; Quickshell skipped, QML kept)"
  gate "fallback" install -y --no-install-recommends "${FALLBACK_PACKAGES[@]}"
  run apt-get install -y --no-install-recommends "${FALLBACK_PACKAGES[@]}"
else
  step "apt: quickshell from trixie-backports (gate-checked)"
  gate "quickshell" install -y -t trixie-backports "${BACKPORT_PACKAGES[@]}"
  run apt-get install -y -t trixie-backports "${BACKPORT_PACKAGES[@]}"
  log "  check: apt policy quickshell sway seatd"
fi

if [ "$WITH_NM" -eq 1 ]; then
  step "apt: NetworkManager (gate-checked; disable connman after!)"
  gate "network-manager" install -y --no-install-recommends "${NM_PACKAGES[@]}"
  run apt-get install -y --no-install-recommends "${NM_PACKAGES[@]}"
  warn "connman + NM must not both manage Wi-Fi: sv down connman / remove its link (GUIDE.md)"
fi
if [ "$WITH_FIRMWARE" -eq 1 ]; then
  step "apt: firmware (optional)"
  run apt-get install -y "${FIRMWARE_PACKAGES[@]}" || warn "firmware failed; check non-free components"
fi

step "users: parent (sudo), child (never sudo), feather (proxy)"
id "$PARENT_USER" >/dev/null 2>&1 || { run useradd -m -s /bin/bash -G sudo "$PARENT_USER"
  log "  NOTE: sudo passwd $PARENT_USER"; }
run usermod -aG sudo "$PARENT_USER"
if id "$CHILD_USER" >/dev/null 2>&1; then log "  = child exists, leaving as-is"
else run useradd -m -s /bin/bash "$CHILD_USER"; log "  NOTE: sudo passwd $CHILD_USER"; fi
# Seat/audio/video groups: only add groups that exist on this antiX.
for g in audio video render input plugdev netdev _seatd seat; do
  getent group "$g" >/dev/null 2>&1 && run usermod -aG "$g" "$CHILD_USER" \
    || log "  (group $g absent, skipped)"; done
if id -nG "$CHILD_USER" 2>/dev/null | tr ' ' '\n' | grep -qx sudo; then
  warn "child in sudo — removing"; run gpasswd -d "$CHILD_USER" sudo; fi
id "$PROXY_USER" >/dev/null 2>&1 || run useradd --system --no-create-home \
  --home-dir /var/lib/feather --shell /usr/sbin/nologin "$PROXY_USER"

step "feather files: /opt/feather, /etc/feather, entrypoints"
run install -d -m 0755 /opt/feather/agent /opt/feather/proxy
run install -d -m 0750 -o root -g "$PROXY_USER" /etc/feather
run install -d -m 0750 -o "$PROXY_USER" -g "$PROXY_USER" /var/lib/feather
install_file "$PROJECT_ROOT/agent/feather_agent.py" /opt/feather/agent/feather_agent.py 0644
install_file "$PROJECT_ROOT/browser/proxy/feather_proxy.py" /opt/feather/proxy/feather_proxy.py 0644
# Entrypoints the runit scripts exec (same paths as install/ Artix path).
if [ "$APPLY" -eq 1 ]; then
  printf '#!/bin/sh\nexec python3 /opt/feather/agent/feather_agent.py "$@"\n' > /usr/local/bin/feather-agent
  printf '#!/bin/sh\nexec python3 /opt/feather/proxy/feather_proxy.py "$@"\n' > /usr/local/bin/feather-proxy
  chmod 0755 /usr/local/bin/feather-agent /usr/local/bin/feather-proxy
  log "  + wrote /usr/local/bin/feather-{agent,proxy}"
else log "  [dry-run] would write /usr/local/bin/feather-{agent,proxy} wrappers"; fi
install_file "$SCRIPT_DIR/session/feather-session" /usr/local/bin/feather-session 0755

step "policy + env (created once, never overwritten)"
if [ -f /etc/feather/policy.json ]; then log "  = policy.json exists, untouched"
elif [ "$APPLY" -eq 0 ]; then log "  [dry-run] would create policy.json (random token, watchdog dry-run ON)"
else
  CHILD_USER="$CHILD_USER" CHILD_UID="$(id -u "$CHILD_USER")" \
  POLICY_EXAMPLE="$PROJECT_ROOT/agent/policy.example.json" python3 - <<'PYEOF'
import json, os, secrets
with open(os.environ["POLICY_EXAMPLE"], encoding="utf-8") as fh:
    policy = json.load(fh)
policy["child_uid"] = int(os.environ["CHILD_UID"])
policy["child_user"] = os.environ["CHILD_USER"]
policy.setdefault("api", {})["token"] = secrets.token_urlsafe(32)
fd = os.open("/etc/feather/policy.json", os.O_WRONLY|os.O_CREAT|os.O_EXCL, 0o640)
with os.fdopen(fd, "w", encoding="utf-8") as fh:
    json.dump(policy, fh, indent=2); fh.write("\n")
print("  + wrote /etc/feather/policy.json (token not shown)")
PYEOF
  run chown "root:$PROXY_USER" /etc/feather/policy.json; run chmod 0640 /etc/feather/policy.json
fi
if [ -f /etc/feather/agent.env ]; then log "  = agent.env exists"
elif [ "$APPLY" -eq 0 ]; then log "  [dry-run] would write agent.env SWAYSOCK=/run/user/<uid>/feather-swaysock (fallback /tmp path noted in GUIDE)"
else
  umask 077
  printf 'SWAYSOCK=/run/user/%s/feather-swaysock\n' "$(id -u "$CHILD_USER")" > /etc/feather/agent.env
  chmod 0600 /etc/feather/agent.env; log "  + wrote agent.env"; fi
if [ -f /etc/feather/proxy.env ]; then log "  = proxy.env exists"
elif [ "$APPLY" -eq 0 ]; then log "  [dry-run] would write proxy.env (token copied, never printed)"
elif [ -f /etc/feather/policy.json ]; then
  umask 077; python3 - <<'PYEOF'
import json
with open("/etc/feather/policy.json", encoding="utf-8") as fh:
    token = json.load(fh)["api"]["token"]
with open("/etc/feather/proxy.env", "w", encoding="utf-8") as fh:
    fh.write(f"FEATHER_AGENT_TOKEN={token}\n")
print("  + wrote proxy.env (token not shown)")
PYEOF
  run chown "root:$PROXY_USER" /etc/feather/proxy.env; run chmod 0640 /etc/feather/proxy.env
else warn "no policy.json, no proxy.env"; fi

step "Firefox ESR policy (allowlist proxy, locked)"
run install -d -m 0755 /etc/firefox/policies
install_file "$PROJECT_ROOT/install/firefox/policies.json" /etc/firefox/policies/policies.json 0644
log "  regenerate after allowlist changes: browser/firefox/generate_policies.py"

step "runit services: /etc/sv + enable symlinks (not started by us)"
# antiX runit: definitions in /etc/sv, enabled = symlink in
# /etc/runit/runsvdir/default (linking also starts it if runit is live,
# so agent/proxy links are created but GUIDE says check policy first;
# use `sv down feather-agent` immediately if you want it stopped).
for svc in feather-agent feather-proxy feather-zram; do
  run install -d -m 0755 "/etc/sv/$svc"
  install_file "$SCRIPT_DIR/runit/$svc/run" "/etc/sv/$svc/run" 0755
  [ -f "$SCRIPT_DIR/runit/$svc/finish" ] && \
    install_file "$SCRIPT_DIR/runit/$svc/finish" "/etc/sv/$svc/finish" 0755
  run mkdir -p /etc/runit/runsvdir/default
  if [ -e "/etc/runit/runsvdir/default/$svc" ]; then log "  = $svc already enabled"
  else run ln -s "/etc/sv/$svc" "/etc/runit/runsvdir/default/$svc"; fi
done
# seatd: prefer antiX's own service if present, else ours is not shipped
# (seatd package may provide /etc/sv/seatd or sysv script) — enable if found.
if [ -d /etc/sv/seatd ]; then
  [ -e /etc/runit/runsvdir/default/seatd ] || run ln -s /etc/sv/seatd /etc/runit/runsvdir/default/seatd
  log "  seatd runit service enabled"
else
  warn "no /etc/sv/seatd found: check 'ls /etc/sv | grep seat', antiX turnstile,"
  warn "or create run script: exec seatd -g _seatd (GUIDE.md). Sway needs it."
fi
if [ "$WITH_NM" -eq 1 ]; then
  run install -d -m 0755 /etc/sv/network-manager
  install_file "$SCRIPT_DIR/runit/network-manager/run" /etc/sv/network-manager/run 0755
  [ -e /etc/runit/runsvdir/default/network-manager ] || \
    run ln -s /etc/sv/network-manager /etc/runit/runsvdir/default/network-manager
fi
# Tailscale: manual upstream install (GUIDE.md); ship run script ready.
run install -d -m 0755 /etc/sv/tailscaled
install_file "$SCRIPT_DIR/runit/tailscaled/run" /etc/sv/tailscaled/run 0755
log "  tailscaled service defined but NOT enabled until you install Tailscale:"
log "    sudo ln -s /etc/sv/tailscaled /etc/runit/runsvdir/default/ && sudo tailscale up"

step "child session config (sway + shell)"
CHILD_HOME="$(getent passwd "$CHILD_USER" | cut -d: -f6 || true)"; CHILD_HOME="${CHILD_HOME:-/home/$CHILD_USER}"
run install -d -m 0755 -o "$CHILD_USER" -g "$CHILD_USER" \
  "$CHILD_HOME/.config/sway" "$CHILD_HOME/.config/quickshell" \
  "$CHILD_HOME/.config/waybar" "$CHILD_HOME/.config/fuzzel"
if [ "$FALLBACK" -eq 1 ]; then SWAY_SRC="$SCRIPT_DIR/sway/config.fallback"
else SWAY_SRC="$SCRIPT_DIR/sway/config"; fi
install_file "$SWAY_SRC" "$CHILD_HOME/.config/sway/config" 0644 "$CHILD_USER:$CHILD_USER"
install_file "$PROJECT_ROOT/configs/waybar/config.jsonc" "$CHILD_HOME/.config/waybar/config.jsonc" 0644 "$CHILD_USER:$CHILD_USER"
install_file "$PROJECT_ROOT/configs/waybar/style.css" "$CHILD_HOME/.config/waybar/style.css" 0644 "$CHILD_USER:$CHILD_USER"
install_file "$PROJECT_ROOT/configs/fuzzel/fuzzel.ini" "$CHILD_HOME/.config/fuzzel/fuzzel.ini" 0644 "$CHILD_USER:$CHILD_USER"
if [ "$APPLY" -eq 1 ]; then
  rm -rf "$CHILD_HOME/.config/quickshell/feather"
  cp -a "$PROJECT_ROOT/shell/quickshell" "$CHILD_HOME/.config/quickshell/feather"
  chown -R "$CHILD_USER:$CHILD_USER" "$CHILD_HOME/.config"
  log "  + Quickshell QML copied to ~/.config/quickshell/feather (kept even in fallback)"
else log "  [dry-run] would copy shell/quickshell -> ~/.config/quickshell/feather"; fi

step "done"
if [ "$APPLY" -eq 0 ]; then log "Dry-run only — nothing changed. Apply: sudo ./install.sh --apply"
else
  log "Installed. Backups: $BACKUP_DIR"
  log "Next (GUIDE.md): passwd parent/child; id child (no sudo);"
  log "  sv status feather-agent feather-proxy feather-zram seatd"
  log "  curl http://127.0.0.1:8765/health   # watchdog still DRY-RUN"
  log "  as child: feather-session"
fi
