# Feather — Tailscale setup (parent ⇄ child laptop)

Goal: Yunus controls the child laptop from his own Linux PC with **no public
IP on either side**. Both machines join one private tailnet; the parent can
reach the child on SSH + the Feather agent port only, and the child cannot
initiate connections back to parent devices. The child joins any WiFi for
normal internet — Tailscale is only the control path, never an exit node.

**Agent port: `8765`.** If you change it in policy.json,
change it in `acl.example.hujson` and in the dashboard's connection settings.

## 1. Create the tailnet and apply the policy

1. Sign up at <https://tailscale.com> (free personal plan is enough).
2. Admin console → **Access controls** → edit the policy file.
3. Paste `acl.example.hujson`, replacing `parent@example.com` with the real
   login email (also in the `tests` block), and the SSH user `child` with the
   child's Linux username. Save — the embedded tests must pass.
4. Admin console → **DNS**: enable **MagicDNS**. This gives the child laptop
   the stable name `child-laptop` (full form `child-laptop.<tailnet>.ts.net`)
   regardless of which WiFi it is on.

> Applying this file replaces the default allow-all policy with
> deny-by-default. Keep the console open in a second tab until verification
> (step 4) passes, so a mistake can't lock you out.

## 2. Parent PC (Yunus's Linux)

```sh
# Arch / Artix:
sudo pacman -S tailscale
sudo systemctl enable --now tailscaled   # Artix: use your init's service command
sudo tailscale up                        # opens a browser login link
tailscale status                         # should list this machine
```

## 3. Child laptop (Artix, 4GB/HDD)

```sh
sudo pacman -S tailscale
# Enable tailscaled with whichever init Artix was installed with, e.g.:
#   OpenRC: sudo rc-update add tailscaled && sudo rc-service tailscaled start
#   runit:  sudo ln -s /etc/runit/sv/tailscaled /run/runit/service/
#   dinit:  sudo dinitctl enable tailscaled
#   s6:     use your s6-rc bundle tooling
sudo tailscale up \
  --hostname=child-laptop \
  --advertise-tags=tag:child-laptop \
  --ssh
```

Notes:

- `--advertise-tags=tag:child-laptop` makes it a **tagged device**: its
  policy identity becomes the tag, and **key expiry is disabled by default**
  for tagged devices, so it won't silently drop off the tailnet after ~180
  days. Verify in the console (Machines → child-laptop → key expiry: disabled).
  If it ever shows an expiry, disable it there manually.
- `--ssh` enables **Tailscale SSH**: the parent logs in with tailnet identity
  (plus periodic re-auth from the `"check"` rule), no SSH keys to manage on
  the child laptop. Plain OpenSSH on port 22 also works through the same
  grant if preferred — pick one; Tailscale SSH is less to maintain.
- Do **not** run `tailscale up --advertise-exit-node` or
  `--advertise-routes=…` on the child, and don't approve routes/exit node for
  it in the console. The policy grants it neither.
- The child account should not have sudo/doas, so Tailscale settings and the
  Feather agent can't be changed from the child's session.

## 4. Verify (from the parent PC)

```sh
tailscale status                       # child-laptop listed, ideally "active"
tailscale ping child-laptop            # direct or relayed path both fine
ssh child@child-laptop                 # Tailscale SSH (or OpenSSH)
curl -s http://child-laptop:8765/health   # Feather agent health check
```

And confirm the child **cannot** initiate back (from the child laptop,
`tailscale ping <parent-hostname>` / SSH to the parent should fail), and that
other ports are closed (from parent: `curl --max-time 3 http://child-laptop:80`
should time out / be denied).

Day-to-day: open the dashboard (`../dashboard/index.html`) and set the agent
URL to `http://child-laptop:8765` plus the agent token. MagicDNS resolves the
name on any network both machines share a tailnet connection through — home,
school, or a hotspot.

## Alternatives (one line each)

- **Headscale** — self-hosted open-source Tailscale control server; same
  clients, but you run/patch a public server, so only if avoiding Tailscale's
  cloud matters more than simplicity.
- **NetBird / ZeroTier** — similar mesh VPNs with their own ACLs; workable,
  but Tailscale's tags + SSH + MagicDNS fit this parent/child model best.
- **Reverse SSH via a VPS** — child dials out to a rented server and the
  parent tunnels through it; needs a paid VPS and manual tunnel babysitting.
- **Cloudflare Tunnel (dashboard-only)** — exposes the agent HTTP API via
  Cloudflare with Access auth, but no SSH/rsync path and it puts a public
  hostname in front of a child's device; not recommended as the main route.
