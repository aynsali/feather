# Feather service files

One set per Artix init system. `../install.sh` detects the init and installs
only the matching set; you normally never copy these by hand.

| Init    | Files here            | Installed to              | Enable command                  |
|---------|-----------------------|---------------------------|---------------------------------|
| OpenRC  | `openrc/<name>`       | `/etc/init.d/<name>`      | `rc-update add <name> default`  |
| runit   | `runit/<name>/run`    | `/etc/runit/sv/<name>/`   | symlink into `/etc/runit/runsvdir/default/` |
| dinit   | `dinit/<name>`        | `/etc/dinit.d/<name>`     | `dinitctl enable <name>`        |
| s6      | `s6/<name>/{run,type}`| `/etc/s6/sv/<name>/`      | `s6-db-reload`, then reboot (see `s6/README.md`) |

Services:

- **feather-agent** — parent control / usage tracking. Runs as **root**
  (it must stop the child's apps). Env: `/etc/feather/agent.env`.
- **feather-proxy** — allowlist web proxy on `127.0.0.1:3128`. Runs as the
  **feather** system user so nftables can exempt exactly that uid.
  Env: `/etc/feather/proxy.env`.
- **tailscaled** — fallback only. The Artix package normally ships its own
  service; the installer keeps the package one when it exists.

## Artix package naming

Service packages follow the pattern `<daemon>-<init>`:

- `seatd-openrc`, `seatd-runit`, `seatd-dinit`, `seatd-s6`
- `elogind-openrc`, `elogind-runit`, `elogind-dinit`, `elogind-s6`
- likewise `dbus-<init>`, `networkmanager-<init>`, `openssh-<init>`,
  `nftables-<init>`, `tailscale-<init>`, `zram-init-<init>`

The installer installs these one by one, so if one name differs in your
repos it warns instead of failing the whole install. Check with
`pacman -Ss <daemon>` and install the right one manually if warned.

Day-to-day control:

```sh
# OpenRC
rc-service feather-agent status
rc-service feather-agent restart
# runit
sv status feather-agent
sv restart feather-agent
# dinit
dinitctl status feather-agent
dinitctl restart feather-agent
# s6
s6-rc -a list
s6-svc -r /run/s6-rc/servicedirs/feather-agent   # path may vary; see s6/README.md
```
