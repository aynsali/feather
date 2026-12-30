# Feather browser filtering — three layers, one allowlist

Website control is defence-in-depth. No single layer is trusted alone;
each covers the others' blind spots. All three read the **same** allowlist:
`websites[]` in the agent policy JSON (`../agent/policy.example.json`).

```
firefox/policies.json        managed Firefox: block all, allow list, no
                             private browsing / DoH / addons / about:config
firefox/generate_policies.py regenerate policies.json from the policy JSON
proxy/feather_proxy.py       filtering forward proxy (CONNECT + HTTP),
                             domain allowlist, visit logging -> agent
proxy/test_proxy.py          matching + live proxy tests
nftables/feather.nft         child uid egress: proxy + DNS + Tailscale
                             + DHCP only; everything else dropped
```

## How the pieces fit

1. **Firefox managed policies** (`/etc/firefox/policies/policies.json`,
   root-owned) make the *intended* browser behave: `WebsiteFilter`
   blocks `<all_urls>` except allowlisted domains (apex + subdomains),
   private browsing off, DNS-over-HTTPS disabled and locked,
   `about:config`/`about:addons`/profiles/support blocked, extension
   installs blocked entirely, proxy forced to Feather's proxy and
   locked, homepage locked to a local start page
   (`file:///usr/share/feather/start.html` — the desktop slice provides
   it; until then it is just a missing-file page, harmless).
   Regenerate after allowlist changes, then restart Firefox:
   ```sh
   python3 firefox/generate_policies.py \
     --policy /etc/feather/policy.json \
     --out /etc/firefox/policies/policies.json
   ```
   Verify in Firefox at `about:policies`. Note Mozilla's limits:
   WebsiteFilter covers http/https only and caps each list at 1000
   entries — fine for a household allowlist.
   *Developer tools are deliberately left enabled* (`DisableDeveloperTools`
   is not set): DevTools cannot override managed policies, and a child
   learning to code may legitimately want them. If the parent disagrees,
   add `"DisableDeveloperTools": true` to `generate_policies.py`.

2. **Filtering proxy** (`feather_proxy.py`, stdlib only, run as the
   `feather` user on `127.0.0.1:3128`) is the browser-independent layer.
   HTTPS goes through `CONNECT`: the hostname is checked against the
   allowlist, then TLS is tunnelled untouched — **no MITM, no custom CA**,
   certificate pinning keeps working, and Feather never sees page content.
   Plain HTTP is forwarded, with a friendly "isn't on your list yet" page
   for blocked hosts (403 for blocked CONNECT). Allowlist semantics:
   `khanacademy.org` allows itself and any subdomain, never lookalikes
   (`notkhanacademy.org`, `khanacademy.org.evil.example`); IP literals
   are denied unless exactly listed. Every visit (domain, time, bytes,
   duration, allowed/blocked) is appended to `visits.jsonl` and POSTed
   best-effort to the agent's `/events/website`, so per-site usage shows
   up next to per-app usage. The allowlist is loaded at startup —
   restart the proxy after policy website changes (service manager's job;
   SIGHUP reload is a noted follow-up).

3. **nftables egress** (`nftables/feather.nft`) makes the proxy
   unavoidable: for the **child uid only**, outbound traffic may go to
   loopback (proxy/agent), `tailscale0`, DHCP, and DNS to the one chosen
   resolver — everything else is logged (rate-limited) and dropped.
   The proxy/agent run as a different user, so their upstream traffic is
   unaffected. The child can join any WiFi (DHCP + association are not
   blocked) but joining grants no general internet — only the allowlist
   through the proxy. Set `child_uid`, `dns_server`, `proxy_port` at the
   top of the file, load as root with `nft -f feather.nft`, and persist
   it via the init system (install slice). *Syntax was not machine-checked
   in the build sandbox (no netlink); run `nft -c -f feather.nft` on the
   laptop before first load.*

## Captive-portal mode (design — not yet implemented)

Hotel/café WiFi often needs a browser sign-in page before any traffic
flows; under the steady-state rules that page is unreachable (not
allowlisted, DNS may be hijacked by the portal). Design:

- Parent (dashboard button) or agent (detects portal: DNS resolves but
  proxy upstream fails + a known probe URL returns a redirect) triggers
  **portal mode for a fixed window, default 5 minutes**.
- The agent, running as root, loads a *separate* nftables table
  `inet feather_portal` that temporarily accepts child egress to
  tcp 80/443 and DNS to the DHCP-provided resolver, and pauses the
  `feather` table's drop for that traffic. Keeping it a separate table
  means reverting is one `nft delete table inet feather_portal` —
  the steady-state rules are never edited in place.
- Auto-revert is mandatory and independent of the dashboard: the agent
  schedules the delete itself (timer thread) and also reverts on
  network change / reboot (portal table is never persisted to disk).
  The child cannot trigger or extend it; the dashboard shows a
  countdown and logs every activation.
- During the window the child could in principle browse generally —
  that is the unavoidable cost of portal sign-in, which is why it is
  parent-triggered, short, logged, and never child-extendable. A
  stricter variant restricts portal mode to the Firefox process only
  via a cgroup/skuid+exe match, if the init/cgroup setup allows it.

## Honest bypass notes

- **DoH / encrypted DNS:** Firefox DoH is disabled+locked. Another
  browser/app doing DoH must still reach a DoH endpoint — those domains
  aren't allowlisted, so the proxy refuses CONNECT and nftables drops
  direct egress. DNS tunnelling through the one allowed resolver is
  possible in theory (slow, noisy, and visible in resolver logs if the
  parent picks a logging/filtered resolver, e.g. a family-filtering one).
- **VPN / proxy apps & extensions:** extensions can't install; a VPN app
  isn't on the app allowlist, so the agent watchdog kills it, and even
  if it ran, nftables drops its egress (only proxy/DNS/Tailscale/DHCP
  leave the child uid). Tailscale itself is parent-controlled — the
  child has no sudo to reconfigure it, and exit-node use should be off
  for the child account.
- **Another browser / portable Firefox:** policies only bind the managed
  install, but the proxy + nftables bind the *uid*, so any browser gets
  the same allowlist and the same logging. The watchdog also kills
  non-allowlisted browser executables.
- **Terminal / coding:** a general shell would defeat app allowlisting
  (curl, python, ssh tunnels), which is why shells/interpreters aren't
  whitelisted and coding happens in the sandboxed Code app (its slice).
  If the sandbox has network access, it must be proxy-only like
  everything else under the child uid.
- **Allowed-site abuse:** an allowlisted site with uploads, comments,
  embedded iframes, or open redirects can carry content the parent
  didn't intend (e.g. video embeds). Allowlisting a domain trusts that
  domain, including its subdomains and CDNs. Choose accordingly;
  per-site daily limits are tracked/reported, hard cutoff is a follow-up.
- **Physical access:** boot media, BIOS, disk removal, or a second
  device are out of scope for software on the laptop — firmware password
  + encrypted disk + household rules are the parent's layer.
- **What Feather does not do:** no TLS interception, no page-content
  inspection, no keylogging. The parent sees domains, times, and
  amounts — enough to parent with, not surveillance of content.

## Tests

```sh
cd browser/proxy && python3 -m unittest test_proxy -v
python3 -m json.tool browser/firefox/policies.json
```

Proxy tests cover subdomain/lookalike/IP matching, disabled-site
exclusion when loading the allowlist, and live behaviour against a local
upstream: allowed HTTP forwarded + logged, blocked HTTP friendly page,
blocked CONNECT 403, allowed CONNECT tunnelled.
