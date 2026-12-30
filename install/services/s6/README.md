# Feather on s6 (Artix)

Artix's s6 setup uses **s6-rc**: service definitions in `/etc/s6/sv/` are
compiled into a database, and only services in the compiled "default"
bundle start at boot. That makes enabling a service a two-step process,
unlike the other inits. This is the main reason GUIDE.md recommends runit
or OpenRC for this laptop — s6 works, it is just more steps.

`install.sh` copies `feather-agent/`, `feather-proxy/` and (if the package
did not provide one) `tailscaled/` into `/etc/s6/sv/`. Then you compile and
enable them:

```sh
# 1. Add the services to the default bundle (one name per line).
#    The bundle file location can vary; find it first:
ls /etc/s6/sv/default/contents.d/ 2>/dev/null || find /etc/s6 -name contents.d
sudo touch /etc/s6/sv/default/contents.d/feather-agent
sudo touch /etc/s6/sv/default/contents.d/feather-proxy
sudo touch /etc/s6/sv/default/contents.d/tailscaled   # only if no package service

# 2. Recompile the service database.
sudo s6-db-reload

# 3. Reboot (simplest and safest), or bring services up live:
sudo s6-rc -u change feather-agent feather-proxy
```

Check status:

```sh
s6-rc -a list                                  # services currently up
sudo s6-svstat /run/s6-rc/servicedirs/feather-agent
```

Notes:

- Each service dir needs a `run` script (executable) and a `type` file
  containing `longrun`. Both are provided here.
- The proxy's `run` script drops privileges with `s6-setuidgid feather`.
- If `s6-db-reload` complains about dependencies, check whether the base
  bundle expects a `network`/`net` service name and add a `dependencies.d/`
  entry matching your system. When in doubt, reboot after step 2 and read
  the boot messages.
- Package naming follows the same pattern as other inits: `seatd-s6`,
  `elogind-s6`, `networkmanager-s6`, `tailscale-s6`, etc.
