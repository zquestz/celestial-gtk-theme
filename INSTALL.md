# Installation Guide

This guide covers installation, customization, and application of the Celestial GTK Theme.

## Requirements

### Required Dependencies

- `bash` (runs the installer; preinstalled on most Linux systems, see below for the BSDs)
- `gtk-murrine-engine` (GTK2 engine)
- `gtk2-engines-pixbuf` or `gtk-engines`

### Optional Dependencies

- `sassc` - For building from source
- `inkscape` - For rendering theme assets
- `optipng` - For optimizing PNG assets
- `kvantum` - For theming Qt applications
- `glib2` - For the GDM login screen theme (`glib-compile-resources` and `gresource`)

## Installing Dependencies

**Fedora/RHEL:**

```bash
sudo dnf install gtk-murrine-engine gtk2-engines
```

**Ubuntu/Debian/Mint:**

```bash
sudo apt install gtk2-engines-murrine gtk2-engines-pixbuf
```

**Arch Linux:**

```bash
sudo pacman -S gtk-engine-murrine gtk-engines
```

**Solus:**

```bash
sudo eopkg it gtk2-engine-murrine gtk-engines
```

**FreeBSD, OpenBSD, NetBSD, and DragonFly:**

The installer needs `bash`, which these systems do not include by default. Install it as root:

```bash
pkg install bash      # FreeBSD and DragonFly
pkg_add bash          # OpenBSD
pkgin install bash    # NetBSD
```

## Quick Install

1. **Clone the repository:**

```bash
git clone https://github.com/zquestz/celestial-gtk-theme.git
cd celestial-gtk-theme
```

2. **Run the installer:**

```bash
./install.sh
```

This will install all theme variants to `~/.themes/` (user) or `/usr/share/themes/` (system-wide if run with sudo). On the BSDs, see [System-Wide Installation](#system-wide-installation) for the system-wide paths.

## Customization Options

The install script provides extensive customization options:

```bash
./install.sh [OPTIONS...]
```

### Available Options

| Option                 | Description                                                                  |
| ---------------------- | ---------------------------------------------------------------------------- |
| `-d, --dest DIR`       | Destination directory (Default: `/home/USER/.themes`)                        |
| `-n, --name NAME`      | Theme name (Default: `Celestial`)                                            |
| `-c, --color VARIANTS` | Color variant [standard\|light\|dark] (Default: All)                         |
| `-t, --theme VARIANTS` | Theme variant [sea\|aliz\|azul\|pueril] (Default: All)                       |
| `-s, --gnome-shell`    | GNOME Shell version [38\|40\|42\|44\|46\|47\|48\|49\|50\|51] (Default: Auto) |
| `-l, --libadwaita`     | Link libadwaita apps to GTK-4.0 theme                                        |
| `-k, --kvantum`        | Install Kvantum theme for Qt applications                                    |
| `-b, --backgrounds`    | Install theme backgrounds                                                    |
| `--alacritty`          | Install Alacritty terminal theme                                             |
| `--copyq`              | Install CopyQ clipboard manager themes                                       |
| `--cursors`            | Install Celestial cursor theme                                               |
| `--foot`               | Install foot terminal theme                                                  |
| `--ghostty`            | Install Ghostty terminal theme                                               |
| `--halloy`             | Install Halloy IRC client themes                                             |
| `--kde`                | Install KDE Plasma themes                                                    |
| `--kitty`              | Install Kitty terminal theme                                                 |
| `--sddm`               | Install SDDM login themes (requires root)                                    |
| `--sniffnet`           | Install Sniffnet network monitor themes                                      |
| `--spotifast`          | Install Spotifast music player themes                                        |
| `--telegram`           | Install Telegram Desktop themes                                              |
| `--ttk`                | Install Tk/ttk themes for Tk applications                                    |
| `--zed`                | Install Zed editor themes                                                    |
| `-g, --gdm`            | Install GDM theme (requires root)                                            |
| `-r, --remove`         | Remove the theme, or the components you flag                                 |
| `-h, --help`           | Show this help                                                               |

### Installation Examples

**Install specific color and theme:**

```bash
./install.sh -t azul -c dark
```

**Install all azul variants:**

```bash
./install.sh -t azul
```

**Install for specific GNOME Shell version:**

```bash
./install.sh -s 48
```

**Install to custom directory:**

```bash
./install.sh -d ~/.local/share/themes
```

**Install GDM theme (requires root):**

```bash
sudo ./install.sh -g -t azul -c dark
```

This themes the GNOME login screen by replacing `/usr/share/gnome-shell/gnome-shell-theme.gresource`, keeping the original as `.bak`. It requires **GNOME 45 or newer** and applies the variant you select to the login screen whether it is showing its light or dark style. GNOME provides no supported hook for login screen themes, so a GNOME update can replace that file and restore the stock login screen - rerun the command if that happens. `sudo ./install.sh -g -r` restores the original.

**Install with libadwaita support:**

```bash
./install.sh -l -t azul -c dark
```

**Install with Kvantum Qt theme support:**

```bash
./install.sh -k -t azul -c dark
```

**Install all variants with Kvantum:**

```bash
./install.sh -k
```

**Install KDE Plasma themes:**

```bash
./install.sh --kde
```

**Install a specific KDE Plasma variant:**

```bash
./install.sh --kde -t azul -c dark
```

**Install SDDM login themes (requires root):**

```bash
sudo ./install.sh --sddm
```

**Install a specific SDDM variant:**

```bash
sudo ./install.sh --sddm -t azul -c dark
```

This installs to `/usr/share/sddm/themes/` (all 12 variants unless `-t`/`-c` narrow it). To apply one:

1. Pick it under **System Settings** > **Colors & Themes** > **Login Screen (SDDM)**.
2. Click **Apply Plasma Settings** on the same page, so the greeter uses your active Celestial color scheme. Without this, login text fields fall back to Breeze colors.

Each login screen defaults to its color's wallpaper, the same image its global theme sets, and the settings page lets you pick a different one per theme.

Pair it with `--kde` for the complete look. It stays a separate flag because the login screen is system-wide, while the KDE themes install per-user.

**Install theme backgrounds:**

```bash
./install.sh -b
```

**Install specific theme backgrounds:**

```bash
./install.sh -b -t azul
```

**Install Alacritty terminal theme:**

```bash
./install.sh --alacritty
```

**Install CopyQ clipboard manager themes:**

```bash
./install.sh --copyq
```

**Install cursor theme:**

```bash
./install.sh --cursors
```

**Install foot terminal theme:**

```bash
./install.sh --foot
```

**Install Ghostty terminal theme:**

```bash
./install.sh --ghostty
```

**Install Halloy IRC client themes:**

```bash
./install.sh --halloy
```

**Install Kitty terminal theme:**

```bash
./install.sh --kitty
```

**Install Sniffnet network monitor themes:**

```bash
./install.sh --sniffnet
```

> These go in the [shared theme folder](#shared-theme-folder). Enter a theme's path in Sniffnet's settings to apply it.

**Install Spotifast music player themes:**

```bash
./install.sh --spotifast
```

> Pick a palette in Spotifast under **Settings** > **Appearance** > **Theme**.
> See [src/extra/spotifast/README.md](src/extra/spotifast/README.md).

**Install Telegram Desktop themes:**

```bash
./install.sh --telegram
```

> These go in the [shared theme folder](#shared-theme-folder). Open a theme with Telegram Desktop to apply it.

**Install Tk/ttk themes:**

```bash
./install.sh --ttk
```

> A per-user install needs `TCLLIBPATH` set, and the theme is selected with a
> `*TkTheme` X resource. See [src/extra/ttk/README.md](src/extra/ttk/README.md).

**Install Zed editor themes:**

```bash
./install.sh --zed
```

**Install everything (theme + backgrounds + Kvantum + Alacritty + CopyQ + cursors + foot + Ghostty + Halloy + Kitty + Sniffnet + Spotifast + Telegram + ttk + Zed):**

```bash
./install.sh -k -b --alacritty --copyq --cursors --foot --ghostty --halloy --kitty --sniffnet --spotifast --telegram --ttk --zed
```

> On KDE Plasma, also add `--kde`.

## Shared Theme Folder

Some apps have no system theme location, or no theme folder at all, so their themes go in a shared folder:

- `~/.local/share/celestial/<app>/` for a user install
- `/usr/share/celestial/<app>/` for a system-wide install (on the BSDs, see [System-Wide Installation](#system-wide-installation))

Like every install flag, these also install the matching GTK themes, system-wide if you use `sudo`. Use `-t` and `-c` to narrow them.

**Sniffnet and Telegram Desktop** always use this folder, because they open a theme from wherever it lives. Enter the path in Sniffnet's settings, or open the file with Telegram. To pick up an updated Telegram theme, open the file again.

**Alacritty, Halloy, Kitty, Spotifast, and Zed** only read per-user config. A user install goes straight into `~/.config/<app>/`, while a system-wide install uses this folder. To use those themes:

- **Alacritty:** add `import = ["/usr/share/celestial/alacritty/Celestial.toml"]` under `[general]` in your `alacritty.toml`.
- **Kitty:** add `include /usr/share/celestial/kitty/Celestial.conf` to your `kitty.conf`.
- **Halloy, Spotifast, and Zed:** symlink or copy the theme into the app's `themes` folder. For example:

  ```bash
  mkdir -p ~/.config/zed/themes
  ln -s /usr/share/celestial/zed/celestial-sea.json ~/.config/zed/themes/
  ```

A symlink or direct path picks up package updates once the app reloads the file. A copy stays as it is until you copy it again.

Flatpak apps normally can't see `/usr/share` and keep their config under `~/.var/app/`, so copy the theme there instead.

## Uninstalling

**Remove installed themes:**

```bash
./install.sh -r
```

**Remove a specific variant:**

```bash
./install.sh -r -t azul -c dark
```

**Remove several components at once:**

```bash
./install.sh -r --sniffnet --telegram --zed
```

> With component flags, `-r` removes those components and leaves the GTK themes in place.

**Remove GDM theme:**

```bash
sudo ./install.sh -g -r
```

**Remove backgrounds:**

```bash
./install.sh -b -r
```

**Remove specific theme backgrounds:**

```bash
./install.sh -b -r -t azul
```

**Remove Kvantum themes:**

```bash
./install.sh -k -r
```

**Remove Alacritty terminal theme:**

```bash
./install.sh --alacritty -r
```

**Remove CopyQ clipboard manager themes:**

```bash
./install.sh --copyq -r
```

**Remove cursor theme:**

```bash
./install.sh --cursors -r
```

**Remove foot terminal theme:**

```bash
./install.sh --foot -r
```

**Remove Ghostty terminal theme:**

```bash
./install.sh --ghostty -r
```

**Remove Halloy IRC client themes:**

```bash
./install.sh --halloy -r
```

**Remove KDE Plasma themes:**

```bash
./install.sh --kde -r
```

**Remove Kitty terminal theme:**

```bash
./install.sh --kitty -r
```

**Remove SDDM login themes:**

```bash
sudo ./install.sh --sddm -r
```

**Remove Sniffnet network monitor themes:**

```bash
./install.sh --sniffnet -r
```

**Remove Spotifast music player themes:**

```bash
./install.sh --spotifast -r
```

**Remove Telegram Desktop themes:**

```bash
./install.sh --telegram -r
```

**Remove Zed editor themes:**

```bash
./install.sh --zed -r
```

## Applying the Theme

### GNOME Desktop

Using GNOME Tweaks:

```bash
gnome-tweaks
```

Go to **Appearance** and select your desired **Celestial** variant.

Or via command line:

```bash
gsettings set org.gnome.desktop.interface gtk-theme "Celestial-Azul-Dark"
gsettings set org.gnome.desktop.wm.preferences theme "Celestial-Azul-Dark"
```

The **GNOME Shell theme** - the panel, overview, and shell menus - is a separate setting that requires the User Themes extension, which GNOME does not enable by default:

```bash
# Fedora
sudo dnf install gnome-shell-extension-user-theme

# Debian/Ubuntu
sudo apt install gnome-shell-extensions

gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com
```

Log out and back in, then select your variant under **Tweaks** > **Appearance** > **Shell**, or:

```bash
gsettings set org.gnome.shell.extensions.user-theme name "Celestial-Azul-Dark"
```

### Xfce Desktop

```bash
xfconf-query -c xsettings -p /Net/ThemeName -s "Celestial-Azul-Dark"
xfconf-query -c xfwm4 -p /general/theme -s "Celestial-Azul-Dark"
```

### Cinnamon Desktop

Open **System Settings** then **Themes** and select your Celestial variant.

### KDE Plasma Desktop

Install with `./install.sh --kde`, then:

1. **Global theme** - open **System Settings** > **Global Theme** and select your Celestial variant. This applies the color scheme, Kvantum widget style, Celestial window decorations, a dark/light Plasma panel, Papirus icons, the Celestial cursor, the color's matching wallpaper, and the Celestial splash screen. Leave "Use desktop layout from theme" unchecked to keep your current panel arrangement.

   To apply only the colors, use **System Settings** > **Colors** instead.

2. **Kvantum variant** - a global theme selects Kvantum as the widget style but cannot choose which Celestial variant Kvantum renders (that lives in Kvantum's own config). Set it once to match:

   ```bash
   kvantummanager --set Celestial-Azul-Dark
   ```

   or use the **Kvantum Manager** GUI. Re-run this whenever you switch to a different Celestial global theme. Kvantum only reads its config at startup, so relaunch any open Qt apps to see the change.

3. **Konsole** - open **Settings** > **Edit Current Profile** > **Appearance** and select the **Celestial** color scheme.

4. **GTK / GNOME apps** - select your Celestial variant under **System Settings** > **Application Style** > **GNOME/GTK Application Style** (a global theme can't set the GTK theme for you).

Requires Plasma 6. The global themes reference the [Papirus icon theme](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) and the Celestial cursors (`./install.sh --cursors`), so install those too. The color schemes also work on Plasma 5, but the global-theme packages use the Plasma 6 format. See the [KDE Plasma README](src/kde/README.md) for details.

### Flatpak Applications

To theme Flatpak apps, run:

```bash
sudo flatpak override --filesystem=~/.themes
```

Or for system-wide themes:

```bash
sudo flatpak override --filesystem=/usr/share/themes
```

## Troubleshooting

### Theme Not Showing Up

1. Make sure you've installed to the correct directory:
   - User themes: `~/.themes/`
   - System themes: `/usr/share/themes/` (`/usr/local/share/themes/` on FreeBSD, OpenBSD, and DragonFly, `/usr/pkg/share/themes/` on NetBSD)

2. Restart your session or reload the theme manager

3. Check that all dependencies are installed

### Flatpak Apps Not Themed

Run the flatpak override commands mentioned in the Applying the Theme section.

### libadwaita Apps Not Themed

libadwaita apps do not follow the selected GTK theme by default. Use the `-l` flag:

```bash
./install.sh -l -t azul -c dark
```

This links the selected variant's stylesheets and assets into `~/.config/gtk-4.0/`, applying the override to GTK 4 apps for your user. To switch variants, rerun the command with a different `-t` and/or `-c` value. Restart running apps to pick up the change.

To remove the override while keeping the installed themes:

```bash
./install.sh -l -r
```

### KDE Qt Apps Not Themed

If Qt/KDE applications still look like plain Breeze after applying a Celestial global theme, make sure the **Kvantum** engine is installed (the `kvantum` package on most distributions) and that you've set the matching variant with `kvantummanager --set Celestial-<variant>`. Without Kvantum, Plasma falls back to the Breeze widget style, though your Celestial color scheme still applies.

If a newly installed color scheme or global theme doesn't appear in System Settings, log out and back in (Plasma caches the theme lists).

## Advanced Installation

### Building from Source

If you want to modify the theme, you can rebuild it from source.

1. Install build dependencies:

```bash
# Fedora/RHEL
sudo dnf install sassc inkscape optipng

# Ubuntu/Debian
sudo apt install sassc inkscape optipng

# Arch Linux
sudo pacman -S sassc inkscape optipng
```

2. Modify SCSS files in `src/*/sass/` directories

3. Compile the theme:

```bash
./parse_sass.sh
```

4. Install your modified theme:

```bash
./install.sh
```

### System-Wide Installation

To install for all users:

```bash
sudo ./install.sh
```

This will install to `/usr/share/themes/` instead of `~/.themes/`.

On FreeBSD, OpenBSD, and DragonFly, system-wide installs use `/usr/local` in place of `/usr`, and NetBSD uses `/usr/pkg`, matching where those systems install desktop packages. Every system-wide path in this guide changes the same way, so the themes go in `/usr/local/share/themes/` or `/usr/pkg/share/themes/`.

### Custom Theme Name

If you want to install with a different name (useful for testing):

```bash
./install.sh -n MyCustomTheme -t azul -c dark
```

This will create `MyCustomTheme-Azul-Dark` in your themes directory.

## Background Wallpapers

Celestial includes a collection of color-coordinated background wallpapers for each theme variant.

On KDE Plasma, combine the flags (`./install.sh --kde -b`) to install them as Plasma wallpaper packages instead.

### Installing Backgrounds

Install backgrounds for all themes:

```bash
./install.sh -b
```

Install backgrounds for specific theme:

```bash
./install.sh -b -t azul
```

Backgrounds will be installed to:

- User install: `~/.local/share/backgrounds/celestial/`
- System-wide install (with sudo): `/usr/share/backgrounds/celestial/`

### Using Backgrounds

After installation, backgrounds will appear in your desktop environment's wallpaper/background settings:

- **GNOME**: Settings > Background
- **Xfce**: Settings Manager > Desktop > Background
- **Cinnamon**: System Settings > Backgrounds. Cinnamon only lists them after a system-wide install; after a user install, add a color's folder there with the **+** button, such as `~/.local/share/backgrounds/celestial/azul/`
- **MATE**: System Settings > Appearance > Background

Backgrounds are grouped by theme color (e.g., "Azul Space" and "Azul Ice" appear together). This allows you to use slideshow mode to automatically rotate through color-coordinated wallpapers!

### Desktop Environment Integration

The installer creates theme-specific XML property files:

- `gnome-background-properties/celestial-aliz.xml`
- `gnome-background-properties/celestial-azul.xml`
- `gnome-background-properties/celestial-pueril.xml`
- `gnome-background-properties/celestial-sea.xml`

(Similar files are created for MATE and Cinnamon in their respective directories)

Each XML file contains only the wallpapers for that specific theme color, making it easy to enable slideshow mode for a consistent color palette.

### Uninstalling Backgrounds

Remove all installed backgrounds:

```bash
./install.sh -b -r
```

Remove specific theme backgrounds:

```bash
./install.sh -b -r -t azul
```
