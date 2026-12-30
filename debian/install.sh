#!/usr/bin/env bash
# Feather base installer — Debian 13 (trixie) stable minimal.
#
#   Sway + everything else : Debian stable
#   Quickshell ONLY        : trixie-backports, pinned (see apt/)
#   No Hyprland. The shell's animations live in Quickshell/QML, so the
#   compositor can be the boring, Debian-native, well-maintained one.
#
# SAFETY MODEL
#   * Dry-run is the DEFAULT. Without --apply this script only prints
#     the commands it would run. It never runs apt, systemctl, useradd
#     or writes any file in dry-run.
#   * With --apply it must run as root (sudo ./install.sh --apply).
#   * Idempotent-ish: existing users are left alone, identical files
#     are not rewritten, /etc/feather/policy.json is never overwritten.
#   * Any file it replaces is first copied to
#     /root/feather-backups/<timestamp>/<original path>.
#   * It does NOT add the Tailscale repo, does NOT enable nftables,
#     does NOT install the Quickshell shell config or Firefox policy,
#     and does NOT start the agent/proxy. Those are separate slices /
#     manual parent steps; see GUIDE.md. Enabling (boot) is done,
#     starting is left to the parent after checking policy.json.
set -euo pipefail

APPLY=0
FORCE=0
WITH_FIRMWARE=0
WITH_SNAPSHOTS=0
CHILD_USER="${CHILD_USER:-child}"
PARENT_USER="${PARENT_USER:-parent}"
PROXY_USER="feather"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
BACKUP_DIR="/root/feather-backups/$(date +%Y%m%d-%H%M%S)"

# Stable packages. One wrong name fails the whole apt transaction, so
# keep this list to the load-bearing set; extras are separate below.
STABLE_PACKAGES=(
  sway swayidle swaylock xwayland
  foot firefox-esr
  pipewire pipewire-pulse pipewire-alsa wireplumber
  network-manager dbus polkitd
  python3 sudo curl ca-certificates openssh-server nftables
  zram-tools btrfs-progs
  wl-clipboard brightnessctl playerctl
  fonts-noto fonts-noto-color-emoji
)
# NOTE: no seatd. On Debian, systemd-logind (already in the base)
# handles seat/session access for Sway. Installing seatd as well only
# creates two competing seat managers. seatd is for non-systemd setups.
BACKPORT_PACKAGES=(quickshell)
FIRMWARE_PACKAGES=(firmware-linux firmware-iwlwifi intel-microcode)
SNAPSHOT_PACKAGES=(snapper)

usage() {
  cat <<'EOF'
Usage: ./install.sh [--apply] [options]

  (no --apply)        Dry-run: print every command, change nothing.
  --apply             Actually install. Must run as root (sudo).
  --child-user NAME   Child account, no sudo ever (default: child)
  --parent-user NAME  Parent admin account, gets sudo (default: parent)
  --with-firmware     Also install firmware-linux, firmware-iwlwifi,
                      intel-microcode (needs non-free-firmware /
                      non-free components in your apt sources)
  --with-snapshots    Also install snapper (config is a manual step,
                      see GUIDE.md; nothing is snapshotted for you)
  --force             Apply even if this is not Debian 13 trixie
  -h, --help          This text
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --force) FORCE=1 ;;
    --with-firmware) WITH_FIRMWARE=1 ;;
    --with-snapshots) WITH_SNAPSHOTS=1 ;;
    --child-user) CHILD_USER="${2:?--child-user needs a name}"; shift ;;
    --parent-user) PARENT_USER="${2:?--parent-user needs a name}"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

log()  { printf '%s\n' "$*"; }
warn() { printf 'WARN: %s\n' "$*" >&2; }
step() { printf '\n== %s ==\n' "$*"; }

# run CMD... — print always, execute only with --apply.
run() {
  printf '  + %s\n' "$*"
  if [ "$APPLY" -eq 1 ]; then
    "$@"
  fi
}

# backup_path PATH — copy an existing file into the timestamped backup
# tree before it is replaced. No-op in dry-run (just says so).
backup_path() {
  local path="$1"
  [ -e "$path" ] || return 0
  if [ "$APPLY" -eq 1 ]; then
    mkdir -p "$BACKUP_DIR$(dirname -- "$path")"
    cp -a -- "$path" "$BACKUP_DIR$path"
    log "  backed up $path -> $BACKUP_DIR$path"
  else
    log "  [dry-run] would back up $path -> $BACKUP_DIR$path (if changed)"
  fi
}

# install_file SRC DEST MODE [OWNER]
install_file() {
  local src="$1" dest="$2" mode="$3" owner="${4:-root:root}"
  if [ ! -f "$src" ]; then
    warn "missing source file, skipping: $src"
    return 0
  fi
  if [ -f "$dest" ] && cmp -s -- "$src" "$dest"; then
    log "  = $dest already up to date"
    return 0
  fi
  backup_path "$dest"
  run install -D -m "$mode" -o "${owner%%:*}" -g "${owner##*:}" -- "$src" "$dest"
}

# ---------------------------------------------------------------- checks
if [ "$CHILD_USER" = "$PARENT_USER" ] || [ "$CHILD_USER" = "root" ] \
   || [ "$PARENT_USER" = "root" ]; then
  echo "child and parent must be two different, non-root accounts" >&2
  exit 2
fi

if [ "$APPLY" -eq 1 ]; then
  if [ "$(id -u)" -ne 0 ]; then
    echo "--apply must run as root: sudo ./install.sh --apply" >&2
    exit 2
  fi
  # shellcheck disable=SC1091
  . /etc/os-release 2>/dev/null || true
  if { [ "${ID:-}" != "debian" ] || [ "${VERSION_CODENAME:-}" != "trixie" ]; } \
     && [ "$FORCE" -ne 1 ]; then
    echo "This is not Debian 13 (trixie): ID=${ID:-?} VERSION_CODENAME=${VERSION_CODENAME:-?}" >&2
    echo "Refusing to apply. Re-run with --force only if you know why." >&2
    exit 2
  fi
else
  log "DRY-RUN (default): printing commands only, changing nothing."
  log "Re-run with: sudo ./install.sh --apply"
fi
log "child=$CHILD_USER (no sudo)  parent=$PARENT_USER (sudo)  proxy user=$PROXY_USER"

# ------------------------------------------------------------------- apt
step "apt: backports source + pinning (quickshell only)"
install_file "$SCRIPT_DIR/apt/feather-backports.sources" \
  /etc/apt/sources.list.d/feather-backports.sources 0644
install_file "$SCRIPT_DIR/apt/feather-backports.pref" \
  /etc/apt/preferences.d/feather-backports.pref 0644

step "apt: update + stable packages (Sway from stable)"
run apt-get update
run apt-get install -y --no-install-recommends "${STABLE_PACKAGES[@]}"

step "apt: quickshell from trixie-backports (the only backport)"
run apt-get install -y -t trixie-backports "${BACKPORT_PACKAGES[@]}"
log "  check afterwards: apt policy quickshell sway"

if [ "$WITH_FIRMWARE" -eq 1 ]; then
  step "apt: firmware/microcode (optional)"
  if ! run apt-get install -y "${FIRMWARE_PACKAGES[@]}"; then
    warn "firmware install failed — check contrib/non-free-firmware/non-free"
    warn "components in /etc/apt/sources.list.d/debian.sources, then retry."
  fi
fi

if [ "$WITH_SNAPSHOTS" -eq 1 ]; then
  step "apt: snapper (optional; configure by hand, see GUIDE.md)"
  if ! run apt-get install -y "${SNAPSHOT_PACKAGES[@]}"; then
    warn "snapper install failed; snapshots are optional, continuing."
  fi
fi

# ----------------------------------------------------------------- users
step "users: parent (sudo), child (never sudo), feather (proxy)"
if id "$PARENT_USER" >/dev/null 2>&1; then
  log "  = parent user '$PARENT_USER' already exists; leaving as-is"
else
  run useradd -m -s /bin/bash -G sudo "$PARENT_USER"
  log "  NOTE: set its password afterwards: sudo passwd $PARENT_USER"
fi
# Make sure an existing parent really is in sudo (idempotent).
run usermod -aG sudo "$PARENT_USER"

if id "$CHILD_USER" >/dev/null 2>&1; then
  log "  = child user '$CHILD_USER' already exists; leaving account as-is"
else
  run useradd -m -s /bin/bash -G audio,video,render,input,plugdev,netdev "$CHILD_USER"
  log "  NOTE: set its password afterwards: sudo passwd $CHILD_USER"
fi
# A child with sudo defeats the whole design. Remove it if present.
if id -nG "$CHILD_USER" 2>/dev/null | tr ' ' '\n' | grep -qx sudo; then
  warn "'$CHILD_USER' is in group sudo — removing (child must not have sudo)"
  run gpasswd -d "$CHILD_USER" sudo
fi

if id "$PROXY_USER" >/dev/null 2>&1; then
  log "  = system user '$PROXY_USER' already exists"
else
  run useradd --system --no-create-home --home-dir /var/lib/feather \
    --shell /usr/sbin/nologin "$PROXY_USER"
fi

# ------------------------------------------------------------ feather fs
step "feather files: /opt/feather, /etc/feather, /var/lib/feather"
run install -d -m 0755 /opt/feather/agent /opt/feather/proxy
run install -d -m 0750 -o root -g "$PROXY_USER" /etc/feather
run install -d -m 0750 -o "$PROXY_USER" -g "$PROXY_USER" /var/lib/feather

install_file "$PROJECT_ROOT/agent/feather_agent.py" \
  /opt/feather/agent/feather_agent.py 0644
install_file "$PROJECT_ROOT/agent/README.md" \
  /opt/feather/agent/README.md 0644
install_file "$PROJECT_ROOT/browser/proxy/feather_proxy.py" \
  /opt/feather/proxy/feather_proxy.py 0644

# policy.json: create once from the example, with a fresh random token
# and the real child uid/user. NEVER overwritten on re-run: parent
# edits and dashboard changes win. The token is never printed.
step "policy: /etc/feather/policy.json (created once, never overwritten)"
POLICY_EXAMPLE="$PROJECT_ROOT/agent/policy.example.json"
if [ -f /etc/feather/policy.json ]; then
  log "  = /etc/feather/policy.json exists; not touching it"
elif [ ! -f "$POLICY_EXAMPLE" ]; then
  warn "agent/policy.example.json not found; no policy.json installed."
  warn "The agent and proxy will not start without /etc/feather/policy.json."
elif [ "$APPLY" -eq 0 ]; then
  log "  [dry-run] would write /etc/feather/policy.json from agent/policy.example.json"
  log "            (random API token generated, child_uid/child_user set,"
  log "             mode 0640 root:$PROXY_USER, watchdog dry-run stays ON)"
else
  CHILD_UID="$(id -u "$CHILD_USER")"
  CHILD_USER="$CHILD_USER" CHILD_UID="$CHILD_UID" \
  POLICY_EXAMPLE="$POLICY_EXAMPLE" python3 - <<'PYEOF'
import json, os, secrets
with open(os.environ["POLICY_EXAMPLE"], encoding="utf-8") as fh:
    policy = json.load(fh)
policy["child_uid"] = int(os.environ["CHILD_UID"])
policy["child_user"] = os.environ["CHILD_USER"]
policy.setdefault("api", {})["token"] = secrets.token_urlsafe(32)
# Safe defaults stay: watchdog dry-run ON, bind stays loopback until
# the parent sets the Tailscale IP by hand.
fd = os.open("/etc/feather/policy.json", os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o640)
with os.fdopen(fd, "w", encoding="utf-8") as fh:
    json.dump(policy, fh, indent=2)
    fh.write("\n")
print("  + wrote /etc/feather/policy.json (token generated, not shown)")
PYEOF
  run chown "root:$PROXY_USER" /etc/feather/policy.json
  run chmod 0640 /etc/feather/policy.json
fi

# Env files: agent gets the stable Sway socket path; proxy gets the
# agent token copied from policy.json (we run as root and can read it;
# the value is never printed). Existing env files are never rewritten.
step "env: /etc/feather/agent.env + proxy.env (created once)"
if [ -f /etc/feather/agent.env ]; then
  log "  = /etc/feather/agent.env exists; not touching it"
elif [ "$APPLY" -eq 0 ]; then
  log "  [dry-run] would write /etc/feather/agent.env with"
  log "            SWAYSOCK=/run/user/<child-uid>/feather-swaysock (mode 0600)"
  log "            (child's Sway config must symlink \$SWAYSOCK there;"
  log "             without it focus tracking idles, enforcement still runs)"
else
  CHILD_UID="$(id -u "$CHILD_USER")"
  umask 077
  printf '# Feather agent environment.\nSWAYSOCK=/run/user/%s/feather-swaysock\n' \
    "$CHILD_UID" > /etc/feather/agent.env
  chmod 0600 /etc/feather/agent.env
  log "  + wrote /etc/feather/agent.env (SWAYSOCK=/run/user/$CHILD_UID/feather-swaysock)"
fi

if [ -f /etc/feather/proxy.env ]; then
  log "  = /etc/feather/proxy.env exists; not touching it"
elif [ "$APPLY" -eq 0 ]; then
  log "  [dry-run] would write /etc/feather/proxy.env with FEATHER_AGENT_TOKEN"
  log "            copied from the new policy.json (mode 0640 root:$PROXY_USER;"
  log "            token value never printed)"
elif [ -f /etc/feather/policy.json ]; then
  umask 077
  python3 - <<'PYEOF'
import json
with open("/etc/feather/policy.json", encoding="utf-8") as fh:
    token = json.load(fh)["api"]["token"]
with open("/etc/feather/proxy.env", "w", encoding="utf-8") as fh:
    fh.write("# Feather proxy environment: token for reporting visits.\n")
    fh.write("FEATHER_AGENT_TOKEN=%s\n" % token)
print("  + wrote /etc/feather/proxy.env (token copied, not shown)")
PYEOF
  run chown "root:$PROXY_USER" /etc/feather/proxy.env
  run chmod 0640 /etc/feather/proxy.env
else
  warn "no policy.json, so no proxy.env; proxy cannot report visits yet."
fi

# ------------------------------------------------------- system config
step "system config: zram, sysctl, systemd units"
install_file "$SCRIPT_DIR/zram/zramswap.default" /etc/default/zramswap 0644
install_file "$SCRIPT_DIR/sysctl/99-feather.conf" /etc/sysctl.d/99-feather.conf 0644
install_file "$SCRIPT_DIR/systemd/feather-agent.service" \
  /etc/systemd/system/feather-agent.service 0644
install_file "$SCRIPT_DIR/systemd/feather-proxy.service" \
  /etc/systemd/system/feather-proxy.service 0644
run sysctl --system

step "services: enable at boot (not started now)"
run systemctl daemon-reload
run systemctl enable NetworkManager.service
run systemctl enable zramswap.service
run systemctl enable feather-agent.service feather-proxy.service
# Tailscale is NOT installed by this script (upstream repo, manual
# parent step in GUIDE.md). If it is already there, enable it.
if [ "$APPLY" -eq 1 ] && command -v tailscaled >/dev/null 2>&1; then
  run systemctl enable tailscaled.service
else
  log "  tailscaled not found / dry-run: install Tailscale by hand (GUIDE.md),"
  log "  then: sudo systemctl enable --now tailscaled && sudo tailscale up"
fi

step "done"
if [ "$APPLY" -eq 0 ]; then
  log "Dry-run only — nothing was changed, apt was never run."
  log "Apply with: sudo ./install.sh --apply"
else
  log "Installed. Backups (if any) are in $BACKUP_DIR"
  log "Next, by hand (GUIDE.md):"
  log "  1. sudo passwd $PARENT_USER ; sudo passwd $CHILD_USER  (if new)"
  log "  2. id $CHILD_USER   # confirm: no sudo group"
  log "  3. apt policy quickshell sway"
  log "  4. Install + log in to Tailscale, set api.bind in policy.json"
  log "  5. sudo systemctl start feather-agent feather-proxy"
  log "     journalctl -u feather-agent -u feather-proxy -f"
  log "  Watchdog is still in DRY-RUN. Read its log before enforcing."
fi
