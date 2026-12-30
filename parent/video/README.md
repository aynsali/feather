# Feather — parent-curated offline video library

Workflow: **Yunus collects videos on his own Linux PC → syncs them to the
child laptop over Tailscale → the child picks from a simple list and watches
offline in mpv.** No YouTube app, no browser video rabbit holes on the child
laptop, and it works with no internet at all once synced.

## Where videos can come from (honest note)

- ✅ Videos you made or own the rights to (family recordings, your uploads).
- ✅ Creative Commons / public-domain content (e.g. CC-licensed channels,
  Khan Academy downloads where their terms allow, archive.org).
- ✅ Files you bought as downloads (DRM-free) or ripped from media you own,
  where local law allows.
- ⚠️ **YouTube:** YouTube's Terms of Service prohibit downloading videos
  except through features YouTube itself provides (e.g. YouTube Premium
  offline downloads inside the YouTube app — those stay inside the app and
  can't be moved to this library). Tools like `yt-dlp` exist and are fine
  for content you have rights to (your own uploads, CC-licensed videos
  where the licence permits), but using them to build an offline library
  from ordinary copyrighted YouTube content violates YouTube's ToS. This
  project doesn't provide circumvention instructions; if a creator offers
  downloads (their site, Patreon, CC licence), use those.
- When in doubt, prefer creators who publish downloadable/CC content — lots
  of kids' educational material is available that way legitimately.

## Recommended format for this laptop (HD 620, HDD, 4GB)

| | Recommendation |
|---|---|
| Resolution | **720p** (1280×720). 1080p wastes disk/bandwidth on this panel. |
| Video codec | **H.264 (AVC)** in `.mp4` — hardware-decoded by the HD 620, smooth and cool. |
| Avoid | **AV1** (no hardware decode on HD 620 → CPU melts, frames drop) and high-bitrate **VP9** (partial/no HW decode). HEVC 8-bit is HW-decoded but H.264 is the safest. |
| Audio | AAC stereo, 96–128 kbps. |
| Bitrate | ~1.5–2.5 Mbps total → roughly **0.7–1.1 GB per hour**; a 20-video library fits easily. |
| Subtitles | Embed or sidecar `.srt` with the same filename — mpv picks them up automatically. |

Convert anything else on the parent PC (fast there, painful on the laptop):

```sh
ffmpeg -i input.mkv -vf scale=-2:720 -c:v libx264 -preset medium -crf 23 \
  -c:a aac -b:a 128k -movflags +faststart "Title.mp4"
```

Name files for a child to browse: `01 - Counting to 100.mp4`,
`Space - How Rockets Work.mp4`. Folders become categories in the launcher.

## Sync to the child laptop

Prereqs: Tailscale up on both machines (`../tailscale/README.md`), `rsync`
on both (`sudo pacman -S rsync`), SSH reachable as `child@child-laptop`.

```sh
mkdir -p ~/Videos/Feather          # parent library folder
# …put videos in there…
./sync-to-child.sh --dry-run       # preview first
./sync-to-child.sh                 # real sync (resumable)
./sync-to-child.sh --bwlimit 2000  # cap at 2 MB/s on slow/shared WiFi
./sync-to-child.sh --delete        # also remove videos deleted here
```

The script uses `rsync --partial --append-verify`, so if WiFi drops mid-file
the next run resumes instead of restarting — important on an HDD over
possibly-relayed Tailscale. Only new/changed files transfer each time.

### One-off file: Taildrop

For a single video without the library workflow:

```sh
tailscale file cp "Title.mp4" child-laptop:
# on the child laptop (or via SSH):
tailscale file get ~/Videos/
```

### Alternative: Syncthing

Syncthing can keep `~/Videos/Feather` ⇄ child `~/Videos` continuously in
sync (send-only on the parent, receive-only on the child), including over
the tailnet. It's nicer if videos change often, but it's another always-on
service on a 4GB/HDD laptop; the rsync script is simpler and runs only when
Yunus chooses. Either is fine — don't run both on the same folder.

## Child side

- `child/mpv.conf` → install as `~/.config/mpv/mpv.conf` (VAAPI hardware
  decode, HDD-friendly cache, resume-where-you-left-off, fullscreen).
  Needs `mpv`, `intel-media-driver`, `libva` on Artix.
- `child/feather-videos.sh` → install as e.g. `~/.local/bin/feather-videos`
  (chmod +x). Lists `~/Videos` newest-first in **fuzzel** and plays the
  choice in mpv. Bind in Sway: `bindsym $mod+v exec feather-videos`.
  Videos must be on the app allowlist (`mpv` allowed in the dashboard).
