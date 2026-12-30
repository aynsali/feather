#!/usr/bin/env bash
# feather-code.sh — Feather "Code" app: a real terminal + editor for coding,
# with the untrusted shell/editor/code inside a bubblewrap (bwrap) sandbox.
#
# Architecture (deliberate):
#   foot (trusted display, OUTSIDE sandbox)  ->  bwrap  ->  bash / micro / python
# foot is NOT put inside the sandbox and the Wayland socket is NOT bound in:
# if sandboxed code could talk to the compositor it could open its own
# windows and reach clipboard-style protocols, which would break the app
# allowlist this launcher exists to protect. Only the child's code is
# sandboxed; foot merely displays it. See ../README.md "Threat model".
#
# Install (parent, via SSH — must be root-owned so the child cannot edit
# the sandbox away):
#   sudo install -o root -g root -m 0755 feather-code.sh /usr/local/bin/feather-code.sh
# Packages on Artix/Arch: bubblewrap foot micro python  (geany optional, see README)
set -eu

# ---------------------------------------------------------------- constants
CODE_DIR_HOST="${FEATHER_CODE_DIR:-$HOME/Code}"   # only writable host dir
SANDBOX_HOME="/home/feather"                      # fake home inside sandbox
SANDBOX_CODE="$SANDBOX_HOME/Code"
NET_FLAG="/etc/feather/code-net-approved"         # root-owned parent flag
ARDUINO_FLAG="/etc/feather/code-arduino-approved" # root-owned parent flag (stage 3+)
# Parent-preinstalled arduino-cli cores/libraries (read-only via the /usr
# bind). If absent, arduino-cli data falls back to ~/Code/arduino-data/.
ARDUINO_DATA_HOST="/usr/local/share/feather/arduino"
EDITOR_BIN="${FEATHER_EDITOR:-micro}"              # micro | hx | helix | nano

DRY_RUN=0
NET_APPROVED=0
ARDUINO=0
INNER=0
MODE="shell"          # shell | editor | exec
EDIT_FILE=""
EXEC_CMD=()

usage() {
    cat <<'EOF'
Feather Code — sandboxed terminal/editor for coding (no network by default)

Usage:
  feather-code.sh                  Open Code terminal (foot + sandboxed shell)
  feather-code.sh FILE             Open FILE (must be inside ~/Code) in the editor
  feather-code.sh --exec CMD ...   Run CMD inside the sandbox, no window
                                   (for parent escape tests, e.g. --exec curl https://example.com)
  feather-code.sh --net-approved   Request network for this session.
                                   Works ONLY if a parent created the root-owned
                                   flag /etc/feather/code-net-approved.
                                   Off by default; never put this in the desktop entry.
  feather-code.sh --arduino        Request Arduino USB-serial access for this
                                   session (stage 3+). Works ONLY if a parent
                                   created the root-owned flag
                                   /etc/feather/code-arduino-approved AND a
                                   board is plugged in. Binds ONLY the
                                   /dev/ttyACM* and /dev/ttyUSB* nodes present
                                   at launch (never all of /dev); still no
                                   network and no real home. Off by default;
                                   the agent/dashboard adds it when the parent
                                   unlocks the Arduino stage. See README.md.
  feather-code.sh --dry-run        Print the exact command that would run, run nothing
                                   (with --arduino, FEATHER_ARDUINO_FAKE_DEVICES=
                                   /dev/ttyACM0 may fake a board for the printout;
                                   honoured in --dry-run ONLY, never a real bind)
  feather-code.sh --help           This help

Environment:
  FEATHER_CODE_DIR   Host code folder (default: ~/Code) — the only writable bind
  FEATHER_EDITOR     micro (default) | hx | helix | nano
                     GUI editors (geany/kate) are refused here: they need the
                     Wayland socket inside the sandbox. See README.md.

Sandbox summary: no network, hidden real home (no ~/.ssh, browser profile,
agent policy or tokens), read-only /usr + minimal /etc, writable ~/Code only,
tmpfs /tmp, own PID/IPC/UTS namespaces, dies with parent, CPU/file/process
limits, nice/ionice so the HDD stays responsive for the rest of the desktop.
EOF
}

die() { printf 'feather-code: %s\n' "$*" >&2; exit 1; }

# ---------------------------------------------------------------- arguments
while [ $# -gt 0 ]; do
    case "$1" in
        --help|-h) usage; exit 0 ;;
        --dry-run) DRY_RUN=1; shift ;;
        --net-approved) NET_APPROVED=1; shift ;;
        --arduino) ARDUINO=1; shift ;;
        --inner) INNER=1; shift ;;   # internal: foot re-invokes us to run bwrap
        --exec)
            MODE="exec"; shift
            [ $# -gt 0 ] || die "--exec needs a command"
            EXEC_CMD=("$@"); break ;;
        --) shift; break ;;
        -*) die "unknown option: $1 (try --help)" ;;
        *)
            [ "$MODE" = "shell" ] || die "only one file at a time"
            MODE="editor"; EDIT_FILE="$1"; shift ;;
    esac
done
# Anything after `--` is treated as the file to edit. (After --exec the
# remaining "$@" IS the command, already captured in EXEC_CMD.)
if [ "$MODE" != "exec" ] && [ $# -gt 0 ]; then
    [ "$MODE" = "shell" ] && [ $# -eq 1 ] || die "unexpected arguments: $*"
    MODE="editor"; EDIT_FILE="$1"
fi

case "$EDITOR_BIN" in
    micro|hx|helix|nano) ;;
    geany|kate|code|codium|code-oss)
        die "FEATHER_EDITOR=$EDITOR_BIN is a GUI editor and cannot run in this sandbox (it would need the Wayland socket). Use micro/hx, or see README.md for the Geany fallback rules." ;;
    *) die "FEATHER_EDITOR must be micro, hx, helix or nano (got: $EDITOR_BIN)" ;;
esac

# ------------------------------------------------------- network approval
# Two conditions, both required: explicit --net-approved AND a root-owned,
# child-unwritable flag file. Sharing the network namespace means FULL
# internet (website allowlist bypassed), so this is a parent decision,
# ideally time-boxed and supervised. Default: --unshare-net.
NET_ARGS=(--unshare-net)
if [ "$NET_APPROVED" -eq 1 ]; then
    if [ ! -e "$NET_FLAG" ]; then
        die "network not approved: $NET_FLAG does not exist. A parent must create it (root-owned) first; see README.md."
    fi
    flag_uid="$(stat -c %u "$NET_FLAG" 2>/dev/null || echo -1)"
    if [ "$flag_uid" != "0" ] || [ -w "$NET_FLAG" ]; then
        die "network flag $NET_FLAG is not root-owned/child-unwritable (uid=$flag_uid); refusing. Fix ownership as parent."
    fi
    NET_ARGS=(--share-net)
fi

# ---------------------------------------------------------- Arduino approval
# Same two-condition rule as network: explicit --arduino AND a root-owned,
# child-unwritable parent flag (created by the parent/agent when the Arduino
# stage is unlocked; remove it to revoke). Even then, ONLY the serial device
# nodes present at launch are bound in (see BWRAP_CMD below) — never the
# whole /dev, never USB generally. The board is reachable; the network,
# real home and agent stay exactly as hidden as in a default session.
# Plug the board in BEFORE launching: nodes are discovered once, here, so a
# board plugged in later will not appear (relaunch the Code app instead).
ARDUINO_DEVICES=()
if [ "$ARDUINO" -eq 1 ]; then
    if [ ! -e "$ARDUINO_FLAG" ]; then
        if [ "$DRY_RUN" -eq 1 ]; then
            printf 'feather-code: WARNING (dry-run): %s does not exist; a real --arduino run would refuse. A parent must create it (root-owned) first; see README.md.\n' "$ARDUINO_FLAG" >&2
        else
            die "Arduino not approved: $ARDUINO_FLAG does not exist. A parent must unlock the Arduino stage first; see README.md."
        fi
    else
        flag_uid="$(stat -c %u "$ARDUINO_FLAG" 2>/dev/null || echo -1)"
        if [ "$flag_uid" != "0" ] || [ -w "$ARDUINO_FLAG" ]; then
            die "Arduino flag $ARDUINO_FLAG is not root-owned/child-unwritable (uid=$flag_uid); refusing. Fix ownership as parent."
        fi
    fi
    # Discover serial nodes present right now. Character devices only, and
    # only the two USB-serial families — this glob can never match disks,
    # input devices, cameras or anything else in /dev.
    for dev in /dev/ttyACM[0-9]* /dev/ttyUSB[0-9]*; do
        [ -c "$dev" ] && ARDUINO_DEVICES+=("$dev")
    done
    # Dry-run-only fake board, so a parent can inspect the exact command on
    # a machine with nothing plugged in. Strictly pattern-checked, and it
    # only ever reaches the printed command, never a real bind.
    if [ "$DRY_RUN" -eq 1 ] && [ -n "${FEATHER_ARDUINO_FAKE_DEVICES:-}" ]; then
        for dev in ${FEATHER_ARDUINO_FAKE_DEVICES//,/ }; do
            case "$dev" in
                /dev/ttyACM[0-9]*|/dev/ttyUSB[0-9]*)
                    case "$dev" in *[!/A-Za-z0-9]*) die "bad fake device: $dev" ;; esac
                    ARDUINO_DEVICES+=("$dev") ;;
                *) die "FEATHER_ARDUINO_FAKE_DEVICES may only name /dev/ttyACM<N> or /dev/ttyUSB<N> (got: $dev)" ;;
            esac
        done
        printf 'feather-code: note (dry-run): using fake Arduino device(s): %s\n' "${ARDUINO_DEVICES[*]}" >&2
    fi
    if [ "${#ARDUINO_DEVICES[@]}" -eq 0 ]; then
        die "no Arduino board found: no /dev/ttyACM* or /dev/ttyUSB* device is present. Plug the board in with a data USB cable, then launch Code again."
    fi
    # The child user must be able to open the node on the host (Arch/Artix:
    # group uucp, see arduino/99-feather-arduino.rules). Binding a node the
    # user cannot open would only fail later, confusingly, inside arduino-cli.
    for dev in "${ARDUINO_DEVICES[@]}"; do
        if [ ! -r "$dev" ] || [ ! -w "$dev" ]; then
            if [ "$DRY_RUN" -eq 1 ]; then
                printf 'feather-code: WARNING (dry-run): %s is not readable/writable by this user; a real run would refuse. Parent: add the child to group uucp and install the udev rules; see README.md.\n' "$dev" >&2
            else
                die "$dev is not readable/writable by this user. Parent: add the child to group uucp (usermod -aG uucp <child>, then re-login) and install arduino/99-feather-arduino.rules; see README.md."
            fi
        fi
    done
fi

# ------------------------------------------------------------ editor target
# The file must live inside ~/Code; map host path -> sandbox path. Reject
# ../ escapes and symlinks pointing out of Code (realpath resolves both).
SANDBOX_EDIT_FILE=""
if [ "$MODE" = "editor" ]; then
    code_real="$(realpath -m "$CODE_DIR_HOST")"
    case "$EDIT_FILE" in
        /*) file_real="$(realpath -m "$EDIT_FILE")" ;;
        *)  file_real="$(realpath -m "$CODE_DIR_HOST/$EDIT_FILE")" ;;
    esac
    case "$file_real" in
        "$code_real"/*) SANDBOX_EDIT_FILE="$SANDBOX_CODE/${file_real#"$code_real"/}" ;;
        *) die "can only edit files inside $CODE_DIR_HOST (got: $EDIT_FILE)" ;;
    esac
fi

# ------------------------------------------------------------- inner command
# Friendly shell: no host rc files are visible, so set the prompt here.
# PS1 is passed via env; bash --norc --noprofile keeps it deterministic.
case "$MODE" in
    shell)
        INNER_CMD=(/usr/bin/bash --norc --noprofile -i) ;;
    editor)
        INNER_CMD=("/usr/bin/$EDITOR_BIN" "$SANDBOX_EDIT_FILE") ;;
    exec)
        INNER_CMD=("${EXEC_CMD[@]}") ;;
esac

# TERM: pass through only known-safe values (env is cleared below anyway).
case "${TERM:-}" in
    foot|foot-extra|xterm-256color|screen-256color|tmux-256color|linux) SAFE_TERM="$TERM" ;;
    *) SAFE_TERM="xterm-256color" ;;
esac
case "${LANG:-}" in
    *[!A-Za-z0-9_.@-]*) SAFE_LANG="C.UTF-8" ;;
    "") SAFE_LANG="C.UTF-8" ;;
    *) SAFE_LANG="$LANG" ;;
esac

# --------------------------------------------------------------- bwrap argv
# Filesystem: empty root tmpfs; read-only /usr; minimal read-only /etc
# basics (NOT all of /etc — no agent config, no credentials); fake home
# tmpfs with only Code bound writable; tmpfs /tmp; fresh /proc (PID ns,
# so host/agent processes are invisible and unkillable) and minimal /dev.
BWRAP_CMD=(
    bwrap
    --die-with-parent
    --new-session                 # block TIOCSTI terminal injection into foot
    --unshare-user
    --unshare-ipc
    --unshare-pid
    --unshare-uts
    --hostname feather-code
    "${NET_ARGS[@]}"
    --cap-drop ALL
    --clearenv
    --setenv PATH /usr/local/bin:/usr/bin:/bin
    --setenv HOME "$SANDBOX_HOME"
    --setenv USER feather
    --setenv LOGNAME feather
    --setenv SHELL /usr/bin/bash
    --setenv TERM "$SAFE_TERM"
    --setenv LANG "$SAFE_LANG"
    --setenv EDITOR "$EDITOR_BIN"
    --setenv PS1 '🌱 code:\w\$ '
    --setenv PYTHONNOUSERSITE 1
    --setenv PIP_NO_INPUT 1
    --setenv XDG_CONFIG_HOME "$SANDBOX_HOME/.config"
    --setenv XDG_CACHE_HOME "$SANDBOX_HOME/.cache"
    --ro-bind /usr /usr
    --symlink usr/bin /bin
    --symlink usr/lib /lib
    --symlink usr/lib /lib64
    --dir /etc
    --ro-bind-try /etc/passwd /etc/passwd
    --ro-bind-try /etc/group /etc/group
    --ro-bind-try /etc/nsswitch.conf /etc/nsswitch.conf
    --ro-bind-try /etc/hosts /etc/hosts
    --ro-bind-try /etc/os-release /etc/os-release
    --ro-bind-try /etc/localtime /etc/localtime
    --ro-bind-try /etc/ld.so.cache /etc/ld.so.cache
    --ro-bind-try /etc/ssl/certs /etc/ssl/certs
    --ro-bind-try /etc/ca-certificates /etc/ca-certificates
    --ro-bind-try /etc/fonts /etc/fonts
    --proc /proc
    --dev /dev
    --tmpfs /tmp
    --tmpfs /run
    --dir "$SANDBOX_HOME"
    --tmpfs "$SANDBOX_HOME"
    --bind "$CODE_DIR_HOST" "$SANDBOX_CODE"
    --chdir "$SANDBOX_CODE"
)
# DNS config only when a parent approved network; otherwise resolv.conf
# (which can leak LAN/router info) stays hidden too.
if [ "$NET_APPROVED" -eq 1 ]; then
    BWRAP_CMD+=(--ro-bind-try /etc/resolv.conf /etc/resolv.conf)
fi
if [ "$ARDUINO" -eq 1 ]; then
    # Serial nodes only, one --dev-bind per node discovered above. These
    # must come AFTER --dev /dev (which mounts the minimal /dev) or the
    # binds would be covered by it. --dev-bind (not --bind) is required:
    # plain --bind mounts nodev, so the node would be visible but unusable.
    for dev in "${ARDUINO_DEVICES[@]}"; do
        BWRAP_CMD+=(--dev-bind "$dev" "$dev")
    done
    # udev's device database, read-only, so arduino-cli board list can
    # identify the board behind the port. After --tmpfs /run, for the same
    # ordering reason. Metadata only; it grants no device access by itself.
    BWRAP_CMD+=(--ro-bind-try /run/udev /run/udev)
    # arduino-cli data (cores/libraries) is parent-preinstalled, offline:
    # prefer the read-only shared dir under /usr (already bound read-only);
    # fall back to ~/Code/arduino-data. Downloads staging goes to tmpfs so a
    # stray core/lib install attempt fails harmlessly with no network.
    if [ -d "$ARDUINO_DATA_HOST/data" ]; then
        BWRAP_CMD+=(
            --setenv ARDUINO_DIRECTORIES_DATA "$ARDUINO_DATA_HOST/data"
            --setenv ARDUINO_DIRECTORIES_USER "$ARDUINO_DATA_HOST/user"
        )
    else
        BWRAP_CMD+=(
            --setenv ARDUINO_DIRECTORIES_DATA "$SANDBOX_CODE/arduino-data/data"
            --setenv ARDUINO_DIRECTORIES_USER "$SANDBOX_CODE/arduino-data/user"
        )
    fi
    BWRAP_CMD+=(
        --setenv ARDUINO_DIRECTORIES_DOWNLOADS /tmp/arduino-downloads
        --setenv ARDUINO_UPDATER_ENABLE_NOTIFICATION false
    )
fi
BWRAP_CMD+=(-- "${INNER_CMD[@]}")

# Resource limits + scheduling priority. Applied in the --inner process so
# they are inherited by bwrap and everything inside, but NOT by foot.
#   -t  CPU seconds per process (crypto-miner / infinite-loop backstop)
#   -f  max file size, 1024-byte blocks (~128 MiB; stops disk-filling)
#   -u  max processes/threads for the uid (fork-bomb mitigation; NOTE:
#       RLIMIT_NPROC is per-uid, not per-sandbox — the Feather agent should
#       also set a cgroup v2 pids.max for a hard per-sandbox cap, see README)
#   -v  virtual memory KiB (3 GiB ceiling on a 4 GiB machine)
#   -n  open files, -s stack KiB, -c core dumps off
apply_limits() {
    ulimit -t 900    2>/dev/null || true
    ulimit -f 131072 2>/dev/null || true
    ulimit -u 384    2>/dev/null || true
    ulimit -v 3145728 2>/dev/null || true
    ulimit -n 1024   2>/dev/null || true
    ulimit -s 8192   2>/dev/null || true
    ulimit -c 0      2>/dev/null || true
}

# nice/ionice: coding must never starve the desktop on a spinning HDD.
PRIO_CMD=(nice -n 10)
if command -v ionice >/dev/null 2>&1; then
    PRIO_CMD+=(ionice -c 2 -n 7)
fi

print_cmd() {
    printf '%q ' "$@"
    printf '\n'
}

# ------------------------------------------------------------------- modes
if [ "$DRY_RUN" -eq 1 ]; then
    if [ "$MODE" = "exec" ]; then
        printf '# limits: ulimit -t 900 -f 131072 -u 384 -v 3145728 -n 1024 -s 8192 -c 0\n'
        print_cmd "${PRIO_CMD[@]}" "${BWRAP_CMD[@]}"
    else
        printf '# outer (trusted display):\n'
        OUTER_CMD=(foot --app-id=feather-code --title="Code — Feather" -e "$0" --inner)
        [ "$NET_APPROVED" -eq 1 ] && OUTER_CMD+=(--net-approved)
        [ "$ARDUINO" -eq 1 ] && OUTER_CMD+=(--arduino)
        [ "$MODE" = "editor" ] && OUTER_CMD+=("$EDIT_FILE")
        print_cmd "${OUTER_CMD[@]}"
        printf '# inner (sandbox; limits: ulimit -t 900 -f 131072 -u 384 -v 3145728 -n 1024 -s 8192 -c 0):\n'
        print_cmd "${PRIO_CMD[@]}" "${BWRAP_CMD[@]}"
    fi
    exit 0
fi

# Real run: Code folder must exist for the bind mount.
mkdir -p "$CODE_DIR_HOST"

if [ "$MODE" = "exec" ] || [ "$INNER" -eq 1 ]; then
    command -v bwrap >/dev/null 2>&1 || die "bubblewrap not installed (pacman -S bubblewrap)"
    if [ "$MODE" = "editor" ]; then
        [ -x "/usr/bin/$EDITOR_BIN" ] || die "editor /usr/bin/$EDITOR_BIN not installed"
        mkdir -p "$(dirname "$file_real")"
    fi
    apply_limits
    exec "${PRIO_CMD[@]}" "${BWRAP_CMD[@]}"
fi

# Outer run: open foot; foot re-invokes this script with --inner, which
# applies limits and execs bwrap. The allowlisted app is THIS launcher —
# never bare foot, never a bare editor (see README.md).
command -v foot >/dev/null 2>&1 || die "foot terminal not installed (pacman -S foot)"
FOOT_ARGS=(--app-id=feather-code --title="Code — Feather" -e "$0" --inner)
[ "$NET_APPROVED" -eq 1 ] && FOOT_ARGS+=(--net-approved)
[ "$ARDUINO" -eq 1 ] && FOOT_ARGS+=(--arduino)
[ "$MODE" = "editor" ] && FOOT_ARGS+=("$EDIT_FILE")
exec foot "${FOOT_ARGS[@]}"
