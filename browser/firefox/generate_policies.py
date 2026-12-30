#!/usr/bin/env python3
"""Generate Firefox managed policies.json from the Feather policy JSON.

Single source of truth is the agent policy (websites[]). Run this after
every website allowlist change, then restart Firefox (policies are read
at startup). Install target on Linux (root-owned, child cannot edit):

    /etc/firefox/policies/policies.json        (install-independent)
    <firefox install dir>/distribution/policies.json   (fallback)

Usage:
    python3 generate_policies.py --policy /etc/feather/policy.json \
        --out /etc/firefox/policies/policies.json
    python3 generate_policies.py --policy policy.example.json  # to stdout

Stdlib only. The generated file is plain JSON (Firefox policies do not
support comments) — explanations live in ../README.md.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

START_PAGE = "file:///usr/share/feather/start.html"
PROXY = "127.0.0.1:3128"


def exceptions_for(domains: list[str]) -> list[str]:
    """WebsiteFilter match patterns: apex + any subdomain, http and https.

    "*://*.khanacademy.org/*" alone does not match the bare apex in
    WebExtension match-pattern semantics, so both patterns are emitted.
    """
    patterns: list[str] = []
    for domain in domains:
        patterns.append(f"*://{domain}/*")
        patterns.append(f"*://*.{domain}/*")
    return patterns


def build_policies(domains: list[str], proxy: str = PROXY,
                   start_page: str = START_PAGE) -> dict:
    return {
        "policies": {
            # The allowlist itself: block everything, except these.
            # (http/https only per Mozilla; the proxy + nftables layers
            # cover everything else, including other browsers.)
            "WebsiteFilter": {
                "Block": ["<all_urls>"],
                "Exceptions": exceptions_for(domains),
            },
            "DisablePrivateBrowsing": True,
            # DoH would bypass the chosen DNS resolver / filtering.
            "DNSOverHTTPS": {"Enabled": False, "Locked": True},
            "BlockAboutConfig": True,
            "BlockAboutAddons": True,
            "BlockAboutProfiles": True,
            "BlockAboutSupport": True,
            # No extension installs at all (a proxy/VPN extension would
            # be an instant bypass). Parent-approved extensions would be
            # added here as explicit installation_mode entries later.
            "ExtensionSettings": {
                "*": {"installation_mode": "blocked"},
            },
            # Force traffic through the Feather proxy as well, so visits
            # are logged even though WebsiteFilter already gates them.
            "Proxy": {
                "Mode": "manual",
                "HTTPProxy": proxy,
                "SSLProxy": proxy,
                "UseHTTPProxyForAllProtocols": True,
                "Passthrough": "",
                "Locked": True,
            },
            "Homepage": {
                "URL": start_page,
                "Locked": True,
                "StartPage": "homepage",
            },
            "NewTabPage": False,
            "NoDefaultBookmarks": True,
            "DisablePocket": True,
            "DisableTelemetry": True,
            "DisableFirefoxStudies": True,
            "OfferToSaveLogins": False,
            "PasswordManagerEnabled": False,
            "DontCheckDefaultBrowser": True,
            # NOTE: "DisableDeveloperTools": true is intentionally NOT set
            # here — see ../README.md. DevTools cannot change managed
            # policies, and a coding child may legitimately want them;
            # the parent can add it if they disagree.
        }
    }


def domains_from_policy(policy: dict) -> list[str]:
    domains = []
    for site in policy.get("websites", []):
        if isinstance(site, str):
            domains.append(site.strip().lower())
        elif isinstance(site, dict) and site.get("enabled", True):
            domains.append(str(site.get("domain", "")).strip().lower())
    # De-duplicate, keep order, drop empties.
    return list(dict.fromkeys(d for d in domains if d))


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--policy", required=True, help="Feather policy JSON")
    ap.add_argument("--out", help="write here instead of stdout")
    ap.add_argument("--proxy", default=PROXY)
    ap.add_argument("--start-page", default=START_PAGE)
    args = ap.parse_args(argv)

    policy = json.loads(Path(args.policy).read_text(encoding="utf-8"))
    domains = domains_from_policy(policy)
    if len(domains) * 2 > 1000:
        print("warning: WebsiteFilter Exceptions capped at 1000 entries "
              "by Firefox; allowlist is too large", file=sys.stderr)
    text = json.dumps(
        build_policies(domains, args.proxy, args.start_page), indent=2) + "\n"
    if args.out:
        Path(args.out).parent.mkdir(parents=True, exist_ok=True)
        Path(args.out).write_text(text, encoding="utf-8")
        print(f"wrote {args.out} ({len(domains)} domains)", file=sys.stderr)
    else:
        sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
