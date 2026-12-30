# Feather wallpaper — fake glass, baked once

Vanilla Sway cannot blur what is behind the bar/launcher, and real blur
would tax the HD 620 every frame. So the blur is baked into the image:
a soft gradient, heavily blurred, saturation lifted (Apple "vibrancy").
Translucent white chrome over it then reads as frosted glass for free.

These are **instructions only** — run on the parent PC or the laptop once,
ship the resulting JPGs. ImageMagick (`magick`, or `convert` on older
installs) is the only tool needed; nothing here runs at login.

## 1. Generate the gradient + blur (1920×1080; use panel native res)

Calm blue → teal → lavender, kept light and low-contrast at the top so
the 72%-white bar stays legible:

```sh
magick -size 1920x1080 \
  -define gradient:direction=East \
  gradient:'#7FB2E5-#8FD0C5' \
  \( -size 1920x1080 radial-gradient:'#C9B8F0-#00000000' \) \
  -compose screen -composite \
  -modulate 100,130 \
  -blur 0x60 \
  -quality 88 wallpaper.jpg
```

Notes:
- `-modulate 100,130` = brightness 100%, saturation 130% (vibrancy lift;
  blur alone turns colour to mud).
- `-blur 0x60` is the frost. Less than 0x40 shows gradient banding/edges;
  more than 0x80 goes flat grey-blue.
- Dark theme variant: use deeper stops (`#1B3A5C-#123B3A`, radial
  `#3A2E5C`) and pair with the dark token swap in the configs.

## 2. Lock variant (35% dim, HIG clear-glass rule)

```sh
magick wallpaper.jpg -fill black -colorize 35% -quality 88 wallpaper-lock.jpg
```

## 3. From a parent-chosen photo instead

Any family/child photo works if it is blurred the same way — detail is
what breaks fake glass:

```sh
magick photo.jpg -resize 1920x1080^ -gravity center -extent 1920x1080 \
  -modulate 100,130 -blur 0x60 -quality 88 wallpaper.jpg
magick wallpaper.jpg -fill black -colorize 35% -quality 88 wallpaper-lock.jpg
```

If the result is bright at the top, raise Waybar glass alpha from 0.72 to
0.82 in `waybar/style.css` (the Reduce-Transparency equivalent) rather
than darkening the whole wallpaper.

## 4. Install

```sh
mkdir -p ~/.config/feather
cp wallpaper.jpg wallpaper-lock.jpg ~/.config/feather/
```

Referenced by `sway/config` (`output * bg … fill`) and
`swaylock/config` (`image=…`). JPG at quality 88 keeps each file a few
hundred KB — kind to the HDD and to swaybg's RAM.
