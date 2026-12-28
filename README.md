# Obsidian Moss

A dark theme for [Omarchy](https://omarchy.org): near-black forest green, sage
cream text, and smoked ash accents with a flash of lime. It comes with an
optional desktop setup: a fully transparent bar with liquid-glass drawers.

![Obsidian Moss with the dashboard drawer open](preview.png)

## Install the theme

```bash
omarchy theme install https://github.com/Anik-tB/omarchy-obsidian-moss-theme
```

This gives you the colors, wallpapers, and matching shell, terminal and btop
styles. It does not change your bar.

## Install the desktop extras (optional)

For the bar and drawers in the screenshots, on Omarchy 4.6 or newer:

```bash
~/.config/omarchy/themes/obsidian-moss/extras/install.sh
```

After `omarchy theme update`, run it again to update the extras too.

The script asks first and backs up everything it replaces. It keeps your dock
pins, idle times and other plugins. To go back:

```bash
~/.config/omarchy/themes/obsidian-moss/extras/uninstall.sh
```

What you get:

- **Bar:** fully transparent, with workspaces, window title, CPU, temperature,
  RAM, clock, battery, tray and quick controls.
- **Glass drawers:** dashboard (calendar, media, system, weather), control
  center, AI agent usage, displays, notifications, and session. The glass is
  clear, bends what is behind it at the edges, and darkens itself over bright
  windows so the text stays readable.
- **Notifications** on the same glass.
- **Dock, menu, volume popup and recording bar** in matching colors.
- **Window look:** tight gaps, quick animations, and blur behind shell surfaces.

![The session drawer](screenshots/session.jpg)

### Good to know

- The bar has no background, so it reads best on wallpapers with a dark top edge.
- The clock uses [Electroharmonix](https://typodermicfonts.com/electroharmonix/)
  if you have it installed. It isn't included here; without it the clock uses
  the normal interface font.
- The music visualizer needs `cava` (`omarchy pkg add cava`).
- Online services: the weather looks up your rough location from your IP
  address (ipwho.is, geo.omarchy.org) and gets forecasts from Open-Meteo or
  wttr.in. Lyrics come from lrclib.net, which is sent the song title and artist.
- It was made on a 1920x1080 laptop, and also tried with a second screen.

## Palette

| Role | Color |
|------|-------|
| Background | `#040704` |
| Foreground | `#d3d7b5` |
| Bright text | `#dee1c8` |
| Accent | `#9ea49b` |
| Red | `#ee585d` |
| Green | `#747f11` |
| Yellow | `#d3dd2c` |
| Cyan | `#7d7a56` |

## Credits

- Wallpapers, both public domain, cropped and shaded at the top:
  [Light rays in a foggy forest](https://commons.wikimedia.org/wiki/File:Light_rays_in_a_foggy_forest_(55092954957).jpg)
  by Ted Moravec (CC0) and
  [Foggy Forest](https://commons.wikimedia.org/wiki/File:Foggy_Forest_(21835502659).jpg)
  by Shenandoah National Park.
- Drawer style inspired by [Caelestia](https://github.com/caelestia-dots/shell).
- Several plugins build on [Omarchy](https://github.com/omacom/omarchy)'s own.

MIT licensed. See [LICENSE](LICENSE).
