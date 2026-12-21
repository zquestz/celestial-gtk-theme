#! /usr/bin/env bash
# shellcheck disable=SC2086
# Celestial GTK Theme Installer
# Version: 1.8.3

ROOT_UID=0
DEST_DIR=
DESTDIR="${DESTDIR:-}"

# System-wide installs go where the OS installs its desktop packages: /usr on
# Linux, /usr/local on FreeBSD, OpenBSD and DragonFly, and /usr/pkg on NetBSD
SYSTEM_NAME="$(uname -s)"
case "${SYSTEM_NAME}" in
  NetBSD) SYSTEM_PREFIX="/usr/pkg" ;;
  *BSD|DragonFly) SYSTEM_PREFIX="/usr/local" ;;
  *) SYSTEM_PREFIX="/usr" ;;
esac

# Destination directory
if [ "$UID" -eq "$ROOT_UID" ]; then
  DEST_DIR="${SYSTEM_PREFIX}/share/themes"
  GTKSV_DIR="${SYSTEM_PREFIX}/share/gtksourceview-4/styles"
  KVANTUM_DIR="${SYSTEM_PREFIX}/share/Kvantum"
  COLOR_SCHEMES_DIR="${SYSTEM_PREFIX}/share/color-schemes"
  PLASMA_LNF_DIR="${SYSTEM_PREFIX}/share/plasma/look-and-feel"
  PLASMA_THEME_DIR="${SYSTEM_PREFIX}/share/plasma/desktoptheme"
  AURORAE_DIR="${SYSTEM_PREFIX}/share/aurorae/themes"
  WALLPAPERS_DIR="${SYSTEM_PREFIX}/share/wallpapers"
  KONSOLE_DIR="${SYSTEM_PREFIX}/share/konsole"
  BG_DIR="${SYSTEM_PREFIX}/share/backgrounds/celestial"
  BG_PROPS_DIRS=(
    "${SYSTEM_PREFIX}/share/gnome-background-properties"
    "${SYSTEM_PREFIX}/share/mate-background-properties"
    # Cinnamon reads only this exact folder (cs_backgrounds.py hardcodes it),
    # so its list goes here even on the BSDs
    "/usr/share/cinnamon-background-properties"
  )
  GHOSTTY_DIR="${SYSTEM_PREFIX}/share/ghostty/themes"
  FOOT_DIR="${SYSTEM_PREFIX}/share/foot/themes"
  COPYQ_DIR="${SYSTEM_PREFIX}/share/copyq/themes"
  CURSORS_DIR="${SYSTEM_PREFIX}/share/icons"
  # Alacritty, Kitty, Zed, Halloy and Spotifast only read per-user config, so
  # a system-wide install stages their themes in the shared folder for users
  # to link or copy from. Sniffnet and Telegram open themes from anywhere.
  SHARE_DIR="${SYSTEM_PREFIX}/share/celestial"
  ALACRITTY_DIR="${SHARE_DIR}/alacritty"
  KITTY_DIR="${SHARE_DIR}/kitty"
  ZED_DIR="${SHARE_DIR}/zed"
  HALLOY_DIR="${SHARE_DIR}/halloy"
  SPOTIFAST_DIR="${SHARE_DIR}/spotifast"
  SNIFFNET_DIR="${SHARE_DIR}/sniffnet"
  TELEGRAM_DIR="${SHARE_DIR}/telegram"
  # Tcl scans subdirectories of every auto_path entry for pkgIndex.tcl, so this
  # is found without pinning a Tcl version into the path. The system lib folder
  # is on auto_path (/usr/lib on Linux), but OpenBSD's Tcl leaves it out and
  # searches /usr/local/lib/tcl instead.
  if [[ "${SYSTEM_NAME}" == "OpenBSD" ]]; then
    TTK_DIR="${SYSTEM_PREFIX}/lib/tcl/celestial-ttk"
  else
    TTK_DIR="${SYSTEM_PREFIX}/lib/celestial-ttk"
  fi
else
  DEST_DIR="$HOME/.themes"
  GTKSV_DIR="$HOME/.local/share/gtksourceview-4/styles"
  KVANTUM_DIR="$HOME/.config/Kvantum"
  COLOR_SCHEMES_DIR="$HOME/.local/share/color-schemes"
  PLASMA_LNF_DIR="$HOME/.local/share/plasma/look-and-feel"
  PLASMA_THEME_DIR="$HOME/.local/share/plasma/desktoptheme"
  AURORAE_DIR="$HOME/.local/share/aurorae/themes"
  WALLPAPERS_DIR="$HOME/.local/share/wallpapers"
  KONSOLE_DIR="$HOME/.local/share/konsole"
  BG_DIR="$HOME/.local/share/backgrounds/celestial"
  BG_PROPS_DIRS=(
    "$HOME/.local/share/gnome-background-properties"
    "$HOME/.local/share/mate-background-properties"
    "$HOME/.local/share/cinnamon-background-properties"
  )
  GHOSTTY_DIR="$HOME/.config/ghostty/themes"
  FOOT_DIR="$HOME/.config/foot/themes"
  COPYQ_DIR="$HOME/.config/copyq/themes"
  CURSORS_DIR="$HOME/.local/share/icons"
  ALACRITTY_DIR="$HOME/.config/alacritty/themes"
  KITTY_DIR="$HOME/.config/kitty/themes"
  ZED_DIR="$HOME/.config/zed/themes"
  HALLOY_DIR="$HOME/.config/halloy/themes"
  SPOTIFAST_DIR="$HOME/.config/spotifast/themes"
  # Sniffnet and Telegram have no theme folder of their own: themes are
  # opened from wherever they live, so they go in the shared folder.
  SHARE_DIR="$HOME/.local/share/celestial"
  SNIFFNET_DIR="${SHARE_DIR}/sniffnet"
  TELEGRAM_DIR="${SHARE_DIR}/telegram"
  # No user directory is on Tcl's auto_path, so a per-user install needs
  # TCLLIBPATH set; install_ttk explains that when it runs.
  TTK_DIR="$HOME/.local/share/celestial-ttk"
fi

# SDDM themes only exist system-wide - the greeter runs before any user
# session - so a live install needs root; non-root runs may stage them into
# a package with DESTDIR
SDDM_THEME_DIR="${SYSTEM_PREFIX}/share/sddm/themes"

REO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${REO_DIR}/src"

THEME_NAME=Celestial
COLOR_VARIANTS=('' '-light' '-dark')
THEME_VARIANTS=('-sea' '-aliz' '-azul' '-pueril')

SHELL_VERSION=""

usage() {
  printf "%s\n" "Celestial GTK Theme Installer v1.8.3"
  printf "%s\n" "Usage: $0 [OPTIONS...]"
  printf "\n%s\n" "OPTIONS:"
  printf "  %-25s%s\n" "-d, --dest DIR" "Destination directory (Default: ${DEST_DIR})"
  printf "  %-25s%s\n" "-n, --name NAME" "Theme name (Default: ${THEME_NAME})"
  printf "  %-25s%s\n" "-c, --color VARIANTS" "Color variant [standard|light|dark] (Default: All)"
  printf "  %-25s%s\n" "-t, --theme VARIANTS" "Theme variant [sea|aliz|azul|pueril] (Default: All)"
  printf "  %-25s%s\n" "-s, --gnome-shell" "GNOME Shell version [38|40|42|44|46|47|48|49|50|51] (Default: Auto)"
  printf "  %-25s%s\n" "-l, --libadwaita" "Link libadwaita apps to GTK-4.0 theme"
  printf "  %-25s%s\n" "-k, --kvantum" "Install Kvantum theme for Qt applications"
  printf "  %-25s%s\n" "-b, --backgrounds" "Install theme backgrounds"
  printf "  %-25s%s\n" "--alacritty" "Install Alacritty terminal theme"
  printf "  %-25s%s\n" "--copyq" "Install CopyQ clipboard manager themes"
  printf "  %-25s%s\n" "--cursors" "Install Celestial cursor theme"
  printf "  %-25s%s\n" "--foot" "Install foot terminal theme"
  printf "  %-25s%s\n" "--ghostty" "Install Ghostty terminal theme"
  printf "  %-25s%s\n" "--halloy" "Install Halloy IRC client themes"
  printf "  %-25s%s\n" "--kde" "Install KDE Plasma themes"
  printf "  %-25s%s\n" "--kitty" "Install Kitty terminal theme"
  printf "  %-25s%s\n" "--sddm" "Install SDDM login themes (requires root)"
  printf "  %-25s%s\n" "--sniffnet" "Install Sniffnet network monitor themes"
  printf "  %-25s%s\n" "--spotifast" "Install Spotifast music player themes"
  printf "  %-25s%s\n" "--telegram" "Install Telegram Desktop themes"
  printf "  %-25s%s\n" "--ttk" "Install Tk/ttk themes for Tk applications"
  printf "  %-25s%s\n" "--zed" "Install Zed editor themes"
  printf "  %-25s%s\n" "-g, --gdm" "Install GDM theme (requires root)"
  printf "  %-25s%s\n" "-r, --remove" "Remove the theme, or the components you flag"
  printf "  %-25s%s\n" "-h, --help" "Show this help"
}

# Uppercase a word's first letter, so sea becomes Sea. GNU sed's \u does this
# too, but BSD sed prints it as a literal u.
capitalize() {
  printf '%s%s\n' "$(printf '%s' "${1:0:1}" | tr '[:lower:]' '[:upper:]')" "${1:1}"
}

# Copying files
install() {
  local dest="${1}"
  local name="${2}"
  local theme="${3}"
  local color="${4}"

  # Capitalize theme and color for display names
  local theme_cap=""
  local color_cap=""

  if [[ -n "${theme}" ]]; then
    theme_cap="-$(capitalize "${theme#-}")"
  fi

  if [[ -n "${color}" ]]; then
    color_cap="-$(capitalize "${color#-}")"
  fi

  local themedir="${DESTDIR}${dest}/${name}${theme_cap}${color_cap}"
  local hdpithemedir="${DESTDIR}${dest}/${name}${theme_cap}${color_cap}-hdpi"
  local xhdpithemedir="${DESTDIR}${dest}/${name}${theme_cap}${color_cap}-xhdpi"

  [[ ${color} == '-dark' ]] && local ELSE_DARK="${color}"
  # ELSE_LIGHT is set but not currently used in theme files
  # shellcheck disable=SC2034
  [[ ${color} == '-light' ]] && local ELSE_LIGHT="${color}"

  [[ -d "${themedir}" ]] && rm -rf "${themedir}"

  echo "Installing '${themedir}'..."
  mkdir -p                                                                            "${themedir}"

  # Icon pairing: Papirus for standard, Papirus-Dark/-Light for dark/light
  local icon_theme="Papirus"
  [[ "${color}" == "-dark" ]] && icon_theme="Papirus-Dark"
  [[ "${color}" == "-light" ]] && icon_theme="Papirus-Light"

  # Install index.theme
  {
    echo "[Desktop Entry]"
    echo "Type=X-GNOME-Metatheme"
    echo "Name=${name}${theme_cap}${color_cap}"
    echo "Comment=A dark modern design theme"
    echo "Encoding=UTF-8"
    echo ""
    echo "[X-GNOME-Metatheme]"
    echo "GtkTheme=${name}${theme_cap}${color_cap}"
    echo "MetacityTheme=${name}${theme_cap}${color_cap}"
    echo "IconTheme=${icon_theme}"
    echo "CursorTheme=Celestial"
    echo "ButtonLayout=menu:minimize,maximize,close"
  } >> "${themedir}/index.theme"

  # Install GNOME Shell Theme
  mkdir -p                                                                            "${themedir}/gnome-shell"
  cd "${SRC_DIR}/gnome-shell" || return
  cp -R pad-osd.css                                                                   "${themedir}/gnome-shell"
  cp -R icons                                                                         "${themedir}/gnome-shell"
  cp -R ./*.svg                                                                       "${themedir}/gnome-shell"
  cp -R common-assets                                                                 "${themedir}/gnome-shell/assets"
  cp -R "assets${ELSE_DARK}"/*.svg                                                    "${themedir}/gnome-shell/assets"
  cp -R "${SHELL_VERSION}/gnome-shell${theme}${ELSE_DARK}.css"                        "${themedir}/gnome-shell/gnome-shell.css"

  cd "${SRC_DIR}/gnome-shell/theme-assets" || return
  cp -R "checkbox${theme}.svg"                                                        "${themedir}/gnome-shell/assets/checkbox.svg"
  cp -R "more-results${theme}.svg"                                                    "${themedir}/gnome-shell/assets/more-results.svg"
  cp -R "toggle-on${theme}${ELSE_DARK}.svg"                                           "${themedir}/gnome-shell/assets/toggle-on.svg"

  # Install GTK+ 2.0 Theme
  mkdir -p                                                                            "${themedir}/gtk-2.0"
  cd "${SRC_DIR}/gtk-2.0" || return
  cp -R {apps.rc,main.rc,panel.rc,xfce-notify.rc}                                     "${themedir}/gtk-2.0"
  cp -R "gtkrc${theme}${color}"                                                       "${themedir}/gtk-2.0/gtkrc"
  cp -R "assets${theme}${ELSE_DARK}"                                                  "${themedir}/gtk-2.0/assets"
  cp -R "menubar-toolbar${ELSE_DARK}.rc"                                              "${themedir}/gtk-2.0/menubar-toolbar.rc"

  # Install GTK+ 3.0 Theme
  mkdir -p                                                                            "${themedir}/gtk-3.0"
  cd "${SRC_DIR}/gtk" || return
  cp -R "assets${theme}"                                                              "${themedir}/gtk-3.0/assets"
  cp -R "gtk-3.0/gtk${theme}${color}.css"                                             "${themedir}/gtk-3.0/gtk.css"
  cp -R "gtk-3.0/gtk${theme}-dark.css"                                                "${themedir}/gtk-3.0/gtk-dark.css"

  cp -R "thumbnail${theme}${ELSE_DARK}.png"                                           "${themedir}/gtk-3.0/thumbnail.png"

  # Install GTK+ 4.0 Theme
  mkdir -p                                                                            "${themedir}/gtk-4.0"
  cp -R "gtk-4.0/gtk${theme}${color}.css"                                             "${themedir}/gtk-4.0/gtk.css"
  cp -R "gtk-4.0/gtk${theme}-dark.css"                                                "${themedir}/gtk-4.0/gtk-dark.css"
  cd "${themedir}/gtk-4.0" || return
  ln -sf ../gtk-3.0/assets  assets
  ln -sf ../gtk-3.0/thumbnail.png thumbnail.png

  # Install CINNAMON Theme
  mkdir -p                                                                            "${themedir}/cinnamon"
  cd "${SRC_DIR}/cinnamon" || return
  cp -R "cinnamon${theme}${ELSE_DARK}.css"                                            "${themedir}/cinnamon/cinnamon.css"
  cp -R "thumbnail${theme}${ELSE_DARK}.png"                                           "${themedir}/cinnamon/thumbnail.png"

  cd "${SRC_DIR}/cinnamon/assets${theme}" || return
  cp -R common-assets/*                                                               "${themedir}/cinnamon"
  cp -R "assets${ELSE_DARK}"/*                                                        "${themedir}/cinnamon"

  # Install Metacity Theme
  mkdir -p                                                                            "${themedir}/metacity-1"
  cd "${SRC_DIR}/metacity-1" || return
  cp -R {thumbnail.png,*.svg,metacity-theme-3.xml}                                    "${themedir}/metacity-1"
  cp -R "metacity-theme-1${theme}.xml"                                                "${themedir}/metacity-1/metacity-theme-1.xml"

  cd "${themedir}/metacity-1" || return
  ln -s metacity-theme-1.xml metacity-theme-2.xml

  # Install xfwm4 Theme
  mkdir -p                                                                            "${themedir}/xfwm4"
  cd "${SRC_DIR}/xfwm4" || return
  cp -R "assets${theme}${color}"/*.png                                                "${themedir}/xfwm4"

  if [[ "${color}" == '-light' ]] ; then
    cp -R "themerc${color}"                                                           "${themedir}/xfwm4/themerc"
  else
    cp -R "themerc${theme}"                                                           "${themedir}/xfwm4/themerc"
  fi

  # Install xfwm4 hdpi Theme
  mkdir -p                                                                            "${hdpithemedir}/xfwm4"
  cp -R "assets${theme}-hdpi${color}"/*.png                                           "${hdpithemedir}/xfwm4"

  if [[ "${color}" == '-light' ]] ; then
    cp -R "themerc${color}"                                                           "${hdpithemedir}/xfwm4/themerc"
  else
    cp -R "themerc${theme}"                                                           "${hdpithemedir}/xfwm4/themerc"
  fi

  # Install xfwm4 xhdpi Theme
  mkdir -p                                                                            "${xhdpithemedir}/xfwm4"
  cp -R "assets${theme}-xhdpi${color}"/*.png                                          "${xhdpithemedir}/xfwm4"

  if [[ "${color}" == '-light' ]] ; then
    cp -R "themerc${color}"                                                           "${xhdpithemedir}/xfwm4/themerc"
  else
    cp -R "themerc${theme}"                                                           "${xhdpithemedir}/xfwm4/themerc"
  fi

  # Install openbox Theme
  mkdir -p                                                                            "${themedir}/openbox-3"
  cd "${SRC_DIR}/openbox-3" || return
  cp -R ./*.xbm                                                                       "${themedir}/openbox-3"
  cp -R "themerc${theme}${ELSE_DARK}"                                                 "${themedir}/openbox-3/themerc"

  # Install labwc Theme
  mkdir -p                                                                            "${themedir}/labwc"
  cd "${SRC_DIR}/labwc" || return
  cp -R assets${theme}${ELSE_LIGHT}/*.png                                             "${themedir}/labwc"
  cp -R "themerc${theme}${ELSE_DARK}${ELSE_LIGHT}"                                    "${themedir}/labwc/themerc"

  # Install Unity Theme
  mkdir -p                                                                            "${themedir}/unity"
  cd "${SRC_DIR}" || return
  cp -R unity                                                                         "${themedir}"

  # Install Plank Theme
  mkdir -p                                                                            "${themedir}/plank"
  cd "${SRC_DIR}/plank/${theme#-}${color}" || return
  cp -R dock.theme                                                                    "${themedir}/plank/"

  # Install GTKSourceView-4 Theme (for gtk+ text editors)
  mkdir -p                                                                            "${DESTDIR}${GTKSV_DIR}/"
  cd "${SRC_DIR}/extra/gtksourceview" || return
  cp -R ./*.xml                                                                       "${DESTDIR}${GTKSV_DIR}/"

  # Fix permissions to ensure all users can read theme files
  # This is especially important when installing to /usr/share/themes with sudo
  if [[ -d "${themedir}" ]]; then
    chmod -R a+r "${themedir}"
    find "${themedir}" -type d -exec chmod a+x {} \;
  fi

  if [[ -d "${hdpithemedir}" ]]; then
    chmod -R a+r "${hdpithemedir}"
    find "${hdpithemedir}" -type d -exec chmod a+x {} \;
  fi

  if [[ -d "${xhdpithemedir}" ]]; then
    chmod -R a+r "${xhdpithemedir}"
    find "${xhdpithemedir}" -type d -exec chmod a+x {} \;
  fi
}

# GDM theming replaces the shell's theme gresource; the original is kept as .bak
GS_THEME_FILE="${SYSTEM_PREFIX}/share/gnome-shell/gnome-shell-theme.gresource"

install_gdm() {
  local theme="${1}"
  local gcolor="${2}"

  # Skip GDM installation when DESTDIR is set (packaging mode)
  # GDM theme installation modifies system files and should not be done during packaging
  if [[ -n "${DESTDIR}" ]]; then
    echo -e "\nSkipping GDM theme installation (DESTDIR is set for packaging)"
    return
  fi

  local ELSE_DARK=""
  [[ "${gcolor}" == '-dark' ]] && ELSE_DARK="${gcolor}"

  echo
  echo "Installing gdm theme..."

  if ! command -v glib-compile-resources >/dev/null || ! command -v gresource >/dev/null; then
    echo "glib-compile-resources and gresource are required (install glib2)! Exit."
    exit 1
  fi

  if [[ ! -f "${GS_THEME_FILE}" ]]; then
    echo "'${GS_THEME_FILE}' not found - is GNOME Shell installed? Skipping GDM theme."
    return
  fi

  # GNOME 45 replaced gnome-shell.css with gnome-shell-{light,dark,high-contrast}.css.
  # Ask the installed gresource which layout it uses rather than guessing a
  # version, and check before making a backup so a refusal leaves no trace.
  if ! gresource list "${GS_THEME_FILE}" | grep -q 'gnome-shell-dark.css'; then
    echo "GDM theming requires GNOME 45 or newer. Skipping."
    return
  fi

  # A file only our theme ships, used to tell ours apart from the stock one
  local ours='theme/assets/checkbox.svg'

  # Never let a repeat run capture our own theme as the "original". The backup
  # step below never replaces an existing backup, but if that backup went
  # missing while our theme is installed there is nothing left to restore.
  if [[ -f "${GS_THEME_FILE}.bak" ]] && gresource list "${GS_THEME_FILE}.bak" | grep -q "${ours}"; then
    echo "'${GS_THEME_FILE}.bak' is a Celestial theme, not the original login screen."
    echo "Reinstall the gnome-shell package to restore it, then run this again."
    return
  fi

  if [[ ! -f "${GS_THEME_FILE}.bak" ]] && gresource list "${GS_THEME_FILE}" | grep -q "${ours}"; then
    echo "'${GS_THEME_FILE}' is already a Celestial theme and the backup is missing."
    echo "Reinstall the gnome-shell package to restore the original, then run this again."
    return
  fi

  # Keep the pristine gresource so we can extract from it and revert later.
  # An existing backup is never replaced, and if the copy fails we stop here
  # rather than compile over the only copy of the original.
  if [[ ! -f "${GS_THEME_FILE}.bak" ]] && ! cp -p "${GS_THEME_FILE}" "${GS_THEME_FILE}.bak"; then
    rm -f "${GS_THEME_FILE}.bak"
    echo "Could not back up '${GS_THEME_FILE}', so the login screen was left as it is."
    exit 1
  fi

  local build
  if ! build="$(mktemp -d "${TMPDIR:-/tmp}/celestial-gdm.XXXXXX")"; then
    echo "Could not create a temporary folder, so the login screen was left as it is."
    exit 1
  fi
  mkdir -p "${build}/assets"

  # Our stylesheet, used for both the light and dark login screens so the
  # variant that was asked for is the one that shows up
  local shell_css="${SRC_DIR}/gnome-shell/${SHELL_VERSION}/gnome-shell${theme}${ELSE_DARK}.css"
  cp "${shell_css}" "${build}/gnome-shell-light.css"
  cp "${shell_css}" "${build}/gnome-shell-dark.css"

  # Assets our stylesheet references
  cp "${SRC_DIR}/gnome-shell/assets${ELSE_DARK}/checkbox-off.svg"          "${build}/assets/checkbox-off.svg"
  cp "${SRC_DIR}/gnome-shell/assets${ELSE_DARK}/toggle-off.svg"            "${build}/assets/toggle-off.svg"
  cp "${SRC_DIR}/gnome-shell/common-assets/window-close-symbolic.svg"      "${build}/assets/window-close-symbolic.svg"
  cp "${SRC_DIR}/gnome-shell/theme-assets/checkbox${theme}.svg"            "${build}/assets/checkbox.svg"
  cp "${SRC_DIR}/gnome-shell/theme-assets/toggle-on${theme}${ELSE_DARK}.svg" "${build}/assets/toggle-on.svg"
  cp "${SRC_DIR}/gnome-shell/common-assets/dash-placeholder.svg"           "${build}/dash-placeholder.svg"
  cp "${SRC_DIR}/gnome-shell/assets${ELSE_DARK}/calendar-today.svg"        "${build}/calendar-today.svg"
  cp "${SRC_DIR}/gnome-shell/gnome-shell-start.svg"                        "${build}/gnome-shell-start.svg"
  cp "${SRC_DIR}/gnome-shell/pad-osd.css"                                  "${build}/pad-osd.css"

  # Files we do not theme are taken from the stock gresource, so the
  # high contrast stylesheet keeps working for anyone who relies on it
  local f
  for f in calendar-today-light.svg workspace-placeholder.svg gnome-shell-high-contrast.css; do
    if gresource list "${GS_THEME_FILE}.bak" | grep -q "/${f}$"; then
      gresource extract "${GS_THEME_FILE}.bak" "/org/gnome/shell/theme/${f}" > "${build}/${f}"
    else
      echo "  note: '${f}' is not in the stock gresource, skipping it"
      : > "${build}/${f}"
    fi
  done

  if ! glib-compile-resources \
    --sourcedir="${build}" \
    --target="${GS_THEME_FILE}" \
    "${SRC_DIR}/gnome-shell/gnome-shell-gdm.gresource.xml"; then
    echo "Failed to compile the login screen theme - restoring the original."
    rm -rf "${build}"
    mv -f "${GS_THEME_FILE}.bak" "${GS_THEME_FILE}"
    exit 1
  fi

  rm -rf "${build}"

  # An incomplete gresource leaves an unstyled login screen. Check for a file
  # only our theme ships, so an untouched stock gresource cannot pass.
  if ! gresource list "${GS_THEME_FILE}" | grep -q "${ours}"; then
    echo "Compiled gresource is missing our theme files - restoring the original."
    mv -f "${GS_THEME_FILE}.bak" "${GS_THEME_FILE}"
    exit 1
  fi

  echo "Installed. Log out for the login screen to pick it up."
  echo "Note: a GNOME update may replace this file and restore the stock login screen."
}

revert_gdm() {
  if [[ -f "${GS_THEME_FILE}.bak" ]]; then
    echo "Reverting '${GS_THEME_FILE}'..."
    rm -rf "${GS_THEME_FILE}"
    mv "${GS_THEME_FILE}.bak" "${GS_THEME_FILE}"
  else
    echo "No backup found at '${GS_THEME_FILE}.bak' - nothing to revert."
  fi
}

while [[ $# -gt 0 ]]; do
  case "${1}" in
    -d|--dest)
      dest="${2}"
      shift 2
      ;;
    -n|--name)
      name="${2}"
      shift 2
      ;;
    -g|--gdm)
      gdm='true'
      shift 1
      ;;
    -l|--libadwaita)
      libadwaita='true'
      shift
      ;;
    -k|--kvantum)
      kvantum='true'
      shift
      ;;
    -b|--backgrounds)
      backgrounds='true'
      shift
      ;;
    --alacritty)
      alacritty='true'
      shift
      ;;
    --copyq)
      copyq='true'
      shift
      ;;
    --cursors)
      cursors='true'
      shift
      ;;
    --foot)
      foot='true'
      shift
      ;;
    --ghostty)
      ghostty='true'
      shift
      ;;
    --halloy)
      halloy='true'
      shift
      ;;
    --ttk)
      ttk='true'
      shift
      ;;
    --kde)
      kde='true'
      shift
      ;;
    --kitty)
      kitty='true'
      shift
      ;;
    --sddm)
      sddm='true'
      shift
      ;;
    --sniffnet)
      sniffnet='true'
      shift
      ;;
    --spotifast)
      spotifast='true'
      shift
      ;;
    --telegram)
      telegram='true'
      shift
      ;;
    --zed)
      zed='true'
      shift
      ;;
    -r|--remove|-u|--uninstall)
      remove='true'
      shift
      ;;
    -s|--gnome-shell)
      case "${2}" in
        38)
          SHELL_VERSION=38
          shift 2
          ;;
        40)
          SHELL_VERSION=40
          shift 2
          ;;
        42)
          SHELL_VERSION=42
          shift 2
          ;;
        44)
          SHELL_VERSION=44
          shift 2
          ;;
        46)
          SHELL_VERSION=46
          shift 2
          ;;
        47)
          SHELL_VERSION=47
          shift 2
          ;;
        48)
          SHELL_VERSION=48
          shift 2
          ;;
        49)
          SHELL_VERSION=49
          shift 2
          ;;
        50)
          SHELL_VERSION=50
          shift 2
          ;;
        51)
          SHELL_VERSION=51
          shift 2
          ;;
        -*)
          break
          ;;
        *)
          echo "ERROR: Unrecognized gnome-shell version '$1'."
          echo "Try '$0 --help' for more information."
          exit 1
          ;;
      esac
      ;;
    -t|--theme)
      shift
      for theme in "${@}"; do
        case "${theme}" in
          sea)
            themes+=("${THEME_VARIANTS[0]}")
            shift 1
            ;;
          aliz)
            themes+=("${THEME_VARIANTS[1]}")
            shift 1
            ;;
          azul)
            themes+=("${THEME_VARIANTS[2]}")
            shift 1
            ;;
          pueril)
            themes+=("${THEME_VARIANTS[3]}")
            shift 1
            ;;
          -*)
            break
            ;;
          *)
            echo "ERROR: Unrecognized theme variant '$1'."
            echo "Try '$0 --help' for more information."
            exit 1
            ;;
        esac
      done
      ;;
    -c|--color)
      shift
      for color in "${@}"; do
        case "${color}" in
          standard)
            colors+=("${COLOR_VARIANTS[0]}")
            lcolors+=("${COLOR_VARIANTS[0]}")
            gcolors+=("${COLOR_VARIANTS[0]}")
            shift
            ;;
          light)
            colors+=("${COLOR_VARIANTS[1]}")
            lcolors+=("${COLOR_VARIANTS[1]}")
            gcolors+=("${COLOR_VARIANTS[1]}")
            shift
            ;;
          dark)
            colors+=("${COLOR_VARIANTS[2]}")
            lcolors+=("${COLOR_VARIANTS[2]}")
            gcolors+=("${COLOR_VARIANTS[2]}")
            shift
            ;;
          -*)
            break
            ;;
          *)
            echo "ERROR: Unrecognized color variant '$1'."
            echo "Try '$0 --help' for more information."
            exit 1
            ;;
        esac
      done
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unrecognized installation option '$1'."
      echo "Try '$0 --help' for more information."
      exit 1
      ;;
  esac
done

if [[ -z "$SHELL_VERSION" ]]; then
  if [[ "$(command -v gnome-shell)" ]]; then
    gnome-shell --version

    SHELL_VERSION="$(gnome-shell --version | cut -d ' ' -f 3 | cut -d . -f -1)"

    if [[ "${SHELL_VERSION:-}" -ge "51" ]]; then
      SHELL_VERSION="51"
    elif [[ "${SHELL_VERSION:-}" -ge "50" ]]; then
      SHELL_VERSION="50"
    elif [[ "${SHELL_VERSION:-}" -ge "49" ]]; then
      SHELL_VERSION="49"
    elif [[ "${SHELL_VERSION:-}" -ge "48" ]]; then
      SHELL_VERSION="48"
    elif [[ "${SHELL_VERSION:-}" -ge "47" ]]; then
      SHELL_VERSION="47"
    elif [[ "${SHELL_VERSION:-}" -ge "46" ]]; then
      SHELL_VERSION="46"
    elif [[ "${SHELL_VERSION:-}" -ge "44" ]]; then
      SHELL_VERSION="44"
    elif [[ "${SHELL_VERSION:-}" -ge "42" ]]; then
      SHELL_VERSION="42"
    elif [[ "${SHELL_VERSION:-}" -ge "40" ]]; then
      SHELL_VERSION="40"
    else
      SHELL_VERSION="38"
    fi
  else
    echo "'gnome-shell' not found, using styles for last gnome-shell version available."
    SHELL_VERSION="51"
  fi
fi

uninstall() {
  local dest="${1}"
  local name="${2}"
  local theme="${3}"
  local color="${4}"

  # Capitalize theme and color for display names (must match install)
  local theme_cap=""
  local color_cap=""

  if [[ -n "${theme}" ]]; then
    theme_cap="-$(capitalize "${theme#-}")"
  fi

  if [[ -n "${color}" ]]; then
    color_cap="-$(capitalize "${color#-}")"
  fi

  local THEME_DIR="${DESTDIR}${dest}/${name}${theme_cap}${color_cap}"
  local HDPI_THEME_DIR="${DESTDIR}${dest}/${name}${theme_cap}${color_cap}-hdpi"
  local XHDPI_THEME_DIR="${DESTDIR}${dest}/${name}${theme_cap}${color_cap}-xhdpi"

  [[ -d "$THEME_DIR" ]] && rm -rf "$THEME_DIR" && echo -e "Uninstalling $THEME_DIR ..."
  [[ -d "$HDPI_THEME_DIR" ]] && rm -rf "$HDPI_THEME_DIR" && echo -e "Uninstalling $HDPI_THEME_DIR ..."
  [[ -d "$XHDPI_THEME_DIR" ]] && rm -rf "$XHDPI_THEME_DIR" && echo -e "Uninstalling $XHDPI_THEME_DIR ..."

  # Remove GTKSourceView files (only Celestial theme files)
  echo -e "Removing GTKSourceView theme files..."
  rm -f "${DESTDIR}${GTKSV_DIR}/celestial.xml"
}

install_kvantum() {
  local name="${1}"
  local theme="${2}"
  local color="${3}"

  # Capitalize theme and color for display names
  local theme_cap=""
  local color_cap=""

  if [[ -n "${theme}" ]]; then
    theme_cap="-$(capitalize "${theme#-}")"
  fi

  if [[ -n "${color}" ]]; then
    color_cap="-$(capitalize "${color#-}")"
  fi

  local kvantum_name="${name}${theme_cap}${color_cap}"
  local kvantum_src="${SRC_DIR}/Kvantum/${kvantum_name}"
  local kvantum_dest="${DESTDIR}${KVANTUM_DIR}/${kvantum_name}"

  # Check if source Kvantum theme exists
  if [[ ! -d "${kvantum_src}" ]]; then
    echo "Warning: Kvantum theme '${kvantum_name}' not found in source directory, skipping..."
    return
  fi

  echo "Installing Kvantum theme '${kvantum_name}'..."
  mkdir -p "${DESTDIR}${KVANTUM_DIR}"
  [[ -d "${kvantum_dest}" ]] && rm -rf "${kvantum_dest}"
  cp -R "${kvantum_src}" "${kvantum_dest}"
}

uninstall_kvantum() {
  local name="${1}"
  local theme="${2}"
  local color="${3}"

  # Capitalize theme and color for display names
  local theme_cap=""
  local color_cap=""

  if [[ -n "${theme}" ]]; then
    theme_cap="-$(capitalize "${theme#-}")"
  fi

  if [[ -n "${color}" ]]; then
    color_cap="-$(capitalize "${color#-}")"
  fi

  local kvantum_name="${name}${theme_cap}${color_cap}"
  local kvantum_dest="${DESTDIR}${KVANTUM_DIR}/${kvantum_name}"

  if [[ -d "${kvantum_dest}" ]]; then
    echo "Uninstalling Kvantum theme '${kvantum_name}'..."
    rm -rf "${kvantum_dest}"
  fi
}

install_kvantum_themes() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  for color in "${color_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      install_kvantum "${name:-${THEME_NAME}}" "${theme}" "${color}"
    done
  done
}

uninstall_kvantum_themes() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  for color in "${color_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      uninstall_kvantum "${name:-${THEME_NAME}}" "${theme}" "${color}"
    done
  done
}

install_kde_variant() {
  local name="${1}"
  local theme="${2}"
  local color="${3}"

  # Capitalize theme and color to match the color scheme / global theme names
  local theme_cap=""
  local color_cap=""

  if [[ -n "${theme}" ]]; then
    theme_cap="-$(capitalize "${theme#-}")"
  fi

  if [[ -n "${color}" ]]; then
    color_cap="-$(capitalize "${color#-}")"
  fi

  local variant="${name}${theme_cap}${color_cap}"

  # Color scheme
  local cs_src="${SRC_DIR}/kde/color-schemes/${variant}.colors"
  if [[ -f "${cs_src}" ]]; then
    cp "${cs_src}" "${DESTDIR}${COLOR_SCHEMES_DIR}/"
    echo "  Installed color scheme ${variant}.colors"
  else
    echo "Warning: color scheme '${variant}.colors' not found, skipping..."
  fi

  # Look-and-Feel (global theme) package; folder name must equal the KPlugin Id
  local lnf_id="com.github.zquestz.${variant}"
  local lnf_src="${SRC_DIR}/kde/look-and-feel/${lnf_id}"
  if [[ -d "${lnf_src}" ]]; then
    local lnf_dest="${DESTDIR}${PLASMA_LNF_DIR}/${lnf_id}"
    [[ -d "${lnf_dest}" ]] && rm -rf "${lnf_dest}"
    cp -R "${lnf_src}" "${lnf_dest}"
    echo "  Installed global theme ${lnf_id}"
  else
    echo "Warning: global theme '${lnf_id}' not found, skipping..."
  fi

  # Window decoration (Aurorae package)
  local aur_src="${SRC_DIR}/kde/aurorae/${variant}"
  if [[ -d "${aur_src}" ]]; then
    local aur_dest="${DESTDIR}${AURORAE_DIR}/${variant}"
    [[ -d "${aur_dest}" ]] && rm -rf "${aur_dest}"
    cp -R "${aur_src}" "${aur_dest}"
    echo "  Installed window decoration ${variant}"
  else
    echo "Warning: window decoration '${variant}' not found, skipping..."
  fi

  # Plasma desktop theme (panel, popups, tooltip)
  local dt_src="${SRC_DIR}/kde/desktoptheme/${variant}"
  if [[ -d "${dt_src}" ]]; then
    local dt_dest="${DESTDIR}${PLASMA_THEME_DIR}/${variant}"
    [[ -d "${dt_dest}" ]] && rm -rf "${dt_dest}"
    cp -R "${dt_src}" "${dt_dest}"
    echo "  Installed Plasma desktop theme ${variant}"
  else
    echo "Warning: Plasma desktop theme '${variant}' not found, skipping..."
  fi
}

uninstall_kde_variant() {
  local name="${1}"
  local theme="${2}"
  local color="${3}"

  local theme_cap=""
  local color_cap=""

  if [[ -n "${theme}" ]]; then
    theme_cap="-$(capitalize "${theme#-}")"
  fi

  if [[ -n "${color}" ]]; then
    color_cap="-$(capitalize "${color#-}")"
  fi

  local variant="${name}${theme_cap}${color_cap}"

  if [[ -f "${DESTDIR}${COLOR_SCHEMES_DIR}/${variant}.colors" ]]; then
    rm -f "${DESTDIR}${COLOR_SCHEMES_DIR}/${variant}.colors"
    echo "  Removed color scheme ${variant}.colors"
  fi

  local lnf_id="com.github.zquestz.${variant}"
  if [[ -d "${DESTDIR}${PLASMA_LNF_DIR}/${lnf_id}" ]]; then
    rm -rf "${DESTDIR}${PLASMA_LNF_DIR:?}/${lnf_id}"
    echo "  Removed global theme ${lnf_id}"
  fi

  if [[ -d "${DESTDIR}${AURORAE_DIR}/${variant}" ]]; then
    rm -rf "${DESTDIR}${AURORAE_DIR:?}/${variant}"
    echo "  Removed window decoration ${variant}"
  fi

  if [[ -d "${DESTDIR}${PLASMA_THEME_DIR}/${variant}" ]]; then
    rm -rf "${DESTDIR}${PLASMA_THEME_DIR:?}/${variant}"
    echo "  Removed Plasma desktop theme ${variant}"
  fi
}

install_konsole() {
  echo "Installing Konsole terminal scheme..."

  mkdir -p "${DESTDIR}${KONSOLE_DIR}"
  cp "${SRC_DIR}/extra/konsole/Celestial.colorscheme" "${DESTDIR}${KONSOLE_DIR}/"
  echo "Konsole scheme installed to ${DESTDIR}${KONSOLE_DIR}/Celestial.colorscheme"
}

uninstall_konsole() {
  echo "Removing Konsole terminal scheme..."

  if [[ -f "${DESTDIR}${KONSOLE_DIR}/Celestial.colorscheme" ]]; then
    rm -f "${DESTDIR}${KONSOLE_DIR}/Celestial.colorscheme"
    echo "Removed ${DESTDIR}${KONSOLE_DIR}/Celestial.colorscheme"
  fi
}

install_kde() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  echo "Installing KDE Plasma themes..."

  mkdir -p "${DESTDIR}${COLOR_SCHEMES_DIR}"
  mkdir -p "${DESTDIR}${PLASMA_LNF_DIR}"
  mkdir -p "${DESTDIR}${PLASMA_THEME_DIR}"
  mkdir -p "${DESTDIR}${AURORAE_DIR}"

  for color in "${color_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      install_kde_variant "${name:-${THEME_NAME}}" "${theme}" "${color}"
      # A global theme references the Kvantum widget style, so ship it too
      install_kvantum "${name:-${THEME_NAME}}" "${theme}" "${color}"
    done
  done

  install_konsole

  echo "KDE Plasma themes installed."
  echo "See INSTALL.md for the post-install steps."
}

uninstall_kde() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  echo "Removing KDE Plasma themes..."

  for color in "${color_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      uninstall_kde_variant "${name:-${THEME_NAME}}" "${theme}" "${color}"
      uninstall_kvantum "${name:-${THEME_NAME}}" "${theme}" "${color}"
    done
  done

  uninstall_konsole

  echo "KDE Plasma themes uninstalled."
}

generate_theme_xml() {
  local theme_name="${1}"
  local bg_dir="${2}"
  local props_dir="${3}"

  local theme_dir="${bg_dir}/${theme_name}"

  # Check if theme directory exists and has backgrounds
  if [[ ! -d "${theme_dir}" ]] || [[ -z "$(ls -A "${theme_dir}"/*.webp 2>/dev/null)" ]]; then
    return
  fi

  local xml_file="${props_dir}/celestial-${theme_name}.xml"

  # Set theme-specific colors
  local pcolor="#000000"
  local scolor="#000000"

  case "${theme_name}" in
    sea)
      pcolor="#2eb398"
      scolor="#1b2224"
      ;;
    azul)
      pcolor="#3498db"
      scolor="#1b1d24"
      ;;
    aliz)
      pcolor="#f0544c"
      scolor="#222222"
      ;;
    pueril)
      pcolor="#97bb72"
      scolor="#222222"
      ;;
  esac

  # Create XML header
  cat > "${xml_file}" << 'EOF_HEADER'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE wallpapers SYSTEM "gnome-wp-list.dtd">
<wallpapers>
EOF_HEADER

  # Add entry for each background file in this theme
  for bg_file in "${theme_dir}"/*.webp; do
    if [[ -f "${bg_file}" ]]; then
      local filename
      filename=$(basename "${bg_file}")
      local bg_name="${filename%.webp}"
      # Replace dashes with spaces for display name
      local display_name="${bg_name//-/ }"

      # Strip DESTDIR from path for XML filename
      local xml_path="${theme_dir#"${DESTDIR}"}"

      cat >> "${xml_file}" << EOF
  <wallpaper deleted="false">
    <name>${display_name}</name>
    <filename>${xml_path}/${filename}</filename>
    <options>zoom</options>
    <shade_type>solid</shade_type>
    <pcolor>${pcolor}</pcolor>
    <scolor>${scolor}</scolor>
  </wallpaper>
EOF
    fi
  done

  echo "</wallpapers>" >> "${xml_file}"
}

# Plasma wallpaper packages name their image file by its real resolution
wallpaper_resolution() {
  case "${1}" in
    Azul-Space)
      echo "2688x1536"
      ;;
    Aliz-Canyon|Azul-Delta|Pueril-Hills|Sea-Glacier)
      echo "5504x3072"
      ;;
    Aliz-Cinnabar|Azul-Labradorite|Pueril-Peridot|Sea-Chrysocolla)
      echo "3840x2160"
      ;;
    *)
      echo "2912x1632"
      ;;
  esac
}

install_background() {
  local theme="${1}"
  local bg_dest="${2}"

  # Remove leading dash from theme name
  local theme_name="${theme#-}"
  local theme_cap
  theme_cap="$(capitalize "${theme_name}")"

  local bg_src="${SRC_DIR}/extra/backgrounds/${theme_name}"

  if [[ ! -d "${bg_src}" ]]; then
    echo "Warning: Background directory '${bg_src}' not found, skipping..."
    return
  fi

  echo "Installing ${theme_cap} backgrounds to '${DESTDIR}${bg_dest}/${theme_name}'..."

  # Create background directory
  mkdir -p "${DESTDIR}${bg_dest}/${theme_name}"

  # Copy background files
  cp -R "${bg_src}"/*.webp "${DESTDIR}${bg_dest}/${theme_name}/" 2>/dev/null || {
    echo "Warning: No background images found in ${bg_src}"
    return
  }
}

# Plasma wallpaper packages (KDE's wallpaper picker); used when -b is combined with --kde
install_wallpaper_packages() {
  local theme="${1}"

  local theme_name="${theme#-}"
  local bg_src="${SRC_DIR}/extra/backgrounds/${theme_name}"

  if [[ ! -d "${bg_src}" ]]; then
    echo "Warning: Background directory '${bg_src}' not found, skipping..."
    return
  fi

  local bg_file wp_name wp_dir
  for bg_file in "${bg_src}"/*.webp; do
    wp_name="$(basename "${bg_file}" .webp)"
    wp_dir="${DESTDIR}${WALLPAPERS_DIR}/Celestial-${wp_name}"
    [[ -d "${wp_dir}" ]] && rm -rf "${wp_dir}"
    mkdir -p "${wp_dir}/contents/images"
    cp "${bg_file}" "${wp_dir}/contents/images/$(wallpaper_resolution "${wp_name}").webp"
    cat > "${wp_dir}/metadata.json" << EOF
{
    "KPackageStructure": "Wallpaper/Images",
    "KPlugin": {
        "Id": "Celestial-${wp_name}",
        "License": "GPL-3.0-or-later",
        "Name": "Celestial ${wp_name//-/ }"
    }
}
EOF
    echo "  Installed wallpaper package Celestial-${wp_name}"
  done
}

uninstall_wallpaper_packages() {
  local theme="${1}"

  local theme_name="${theme#-}"
  local bg_file wp_name
  for bg_file in "${SRC_DIR}/extra/backgrounds/${theme_name}"/*.webp; do
    wp_name="Celestial-$(basename "${bg_file}" .webp)"
    if [[ -d "${DESTDIR}${WALLPAPERS_DIR}/${wp_name}" ]]; then
      rm -rf "${DESTDIR}${WALLPAPERS_DIR:?}/${wp_name}"
      echo "  Removed wallpaper package ${wp_name}"
    fi
  done
}

install_backgrounds() {
  local theme_list=("${themes[@]}")

  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  # With --kde, backgrounds install as Plasma wallpaper packages instead
  if [[ "${kde:-}" == 'true' ]]; then
    echo "Installing Celestial wallpapers for KDE Plasma..."
    for theme in "${theme_list[@]}"; do
      install_wallpaper_packages "${theme}"
    done
    echo "Wallpapers installed to ${DESTDIR}${WALLPAPERS_DIR}"
    return
  fi

  echo "Installing Celestial backgrounds..."

  for theme in "${theme_list[@]}"; do
    install_background "${theme}" "${BG_DIR}"
  done

  # Generate per-theme XML files for all desktop environments with installed backgrounds
  for props_dir in "${BG_PROPS_DIRS[@]}"; do
    mkdir -p "${DESTDIR}${props_dir}"
    for theme in "${theme_list[@]}"; do
      local theme_name="${theme#-}"
      generate_theme_xml "${theme_name}" "${DESTDIR}${BG_DIR}" "${DESTDIR}${props_dir}"
      if [[ -f "${DESTDIR}${props_dir}/celestial-${theme_name}.xml" ]]; then
        echo "Generated ${DESTDIR}${props_dir}/celestial-${theme_name}.xml"
      fi
    done
  done

  echo "Backgrounds installed successfully!"
  echo "Location: ${DESTDIR}${BG_DIR}"
  echo "You can now select them from your desktop environment's background settings."
}

uninstall_background() {
  local theme="${1}"
  local bg_dest="${2}"

  # Remove leading dash from theme name
  local theme_name="${theme#-}"
  local theme_cap
  theme_cap="$(capitalize "${theme_name}")"

  echo "Removing ${theme_cap} backgrounds..."

  # Remove background directory
  if [[ -d "${DESTDIR}${bg_dest}/${theme_name}" ]]; then
    rm -rf "${DESTDIR}${bg_dest:?}/${theme_name}"
    echo "  Removed ${DESTDIR}${bg_dest}/${theme_name}"
  fi

}

uninstall_backgrounds() {
  local theme_list=("${themes[@]}")

  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  # With --kde, remove the Plasma wallpaper packages instead
  if [[ "${kde:-}" == 'true' ]]; then
    echo "Removing Celestial wallpapers for KDE Plasma..."
    for theme in "${theme_list[@]}"; do
      uninstall_wallpaper_packages "${theme}"
    done
    return
  fi

  echo "Uninstalling Celestial backgrounds..."

  for theme in "${theme_list[@]}"; do
    uninstall_background "${theme}" "${BG_DIR}"
  done

  # Remove XML files for uninstalled themes
  for theme in "${theme_list[@]}"; do
    local theme_name="${theme#-}"
    for props_dir in "${BG_PROPS_DIRS[@]}"; do
      if [[ -f "${DESTDIR}${props_dir}/celestial-${theme_name}.xml" ]]; then
        rm -f "${DESTDIR}${props_dir}/celestial-${theme_name}.xml"
        echo "Removed ${DESTDIR}${props_dir}/celestial-${theme_name}.xml"
      fi
    done
  done

  # Remove background directory if empty
  if [[ -d "${DESTDIR}${BG_DIR}" ]] && [[ -z "$(ls -A "${DESTDIR}${BG_DIR}" 2>/dev/null)" ]]; then
    rmdir "${DESTDIR}${BG_DIR}" 2>/dev/null
    echo "Removed empty directory ${DESTDIR}${BG_DIR}"
  fi

  echo "Backgrounds uninstalled successfully!"
}

link_libadwaita() {
  local dest="${1}"
  local name="${2}"
  local theme="${3}"
  local lcolor="${4}"

  # Capitalize theme and color for display names (must match install)
  local theme_cap=""
  local color_cap=""

  if [[ -n "${theme}" ]]; then
    theme_cap="-$(capitalize "${theme#-}")"
  fi

  if [[ -n "${lcolor}" ]]; then
    color_cap="-$(capitalize "${lcolor#-}")"
  fi

  # Skip libadwaita linking when DESTDIR is set (packaging mode)
  if [[ -n "${DESTDIR}" ]]; then
    echo -e "\nSkipping libadwaita linking (DESTDIR is set for packaging)"
    return
  fi

  local THEME_DIR="${dest}/${name}${theme_cap}${color_cap}"

  echo -e "\nLink '$THEME_DIR/gtk-4.0' to '${HOME}/.config/gtk-4.0' for libadwaita..."

  mkdir -p                                                                      "${HOME}/.config/gtk-4.0"
  ln -sf "${THEME_DIR}/gtk-4.0/assets"                                          "${HOME}/.config/gtk-4.0/assets"
  ln -sf "${THEME_DIR}/gtk-4.0/gtk.css"                                         "${HOME}/.config/gtk-4.0/gtk.css"
  ln -sf "${THEME_DIR}/gtk-4.0/gtk-dark.css"                                    "${HOME}/.config/gtk-4.0/gtk-dark.css"
}

uninstall_link() {
  rm -rf "${HOME}/.config/gtk-4.0"/{assets,gtk.css,gtk-dark.css}
}

install_alacritty() {
  echo "Installing Alacritty terminal theme..."

  mkdir -p "${DESTDIR}${ALACRITTY_DIR}"
  cp "${SRC_DIR}/extra/alacritty/Celestial.toml" "${DESTDIR}${ALACRITTY_DIR}/"
  echo "Alacritty theme installed to ${DESTDIR}${ALACRITTY_DIR}/Celestial.toml"

  if [[ "${UID}" -eq "${ROOT_UID}" ]]; then
    echo "Alacritty does not read this folder. Import the file under [general] in your alacritty.toml:"
    echo "  import = [\"${ALACRITTY_DIR}/Celestial.toml\"]"
  fi
}

uninstall_alacritty() {
  echo "Removing Alacritty terminal theme..."

  if [[ -f "${DESTDIR}${ALACRITTY_DIR}/Celestial.toml" ]]; then
    rm -f "${DESTDIR}${ALACRITTY_DIR}/Celestial.toml"
    echo "Removed ${DESTDIR}${ALACRITTY_DIR}/Celestial.toml"
  else
    echo "Alacritty theme not found at ${DESTDIR}${ALACRITTY_DIR}/Celestial.toml"
  fi

  remove_empty_share_dir alacritty
}

install_foot() {
  echo "Installing foot terminal theme..."

  mkdir -p "${DESTDIR}${FOOT_DIR}"
  cp "${SRC_DIR}/extra/foot/Celestial" "${DESTDIR}${FOOT_DIR}/"
  echo "foot theme installed to ${DESTDIR}${FOOT_DIR}/Celestial"
}

uninstall_foot() {
  echo "Removing foot terminal theme..."

  if [[ -f "${DESTDIR}${FOOT_DIR}/Celestial" ]]; then
    rm -f "${DESTDIR}${FOOT_DIR}/Celestial"
    echo "Removed ${DESTDIR}${FOOT_DIR}/Celestial"
  else
    echo "foot theme not found at ${DESTDIR}${FOOT_DIR}/Celestial"
  fi
}

install_ghostty() {
  echo "Installing Ghostty terminal theme..."

  mkdir -p "${DESTDIR}${GHOSTTY_DIR}"
  cp "${SRC_DIR}/extra/ghostty/Celestial" "${DESTDIR}${GHOSTTY_DIR}/"
  echo "Ghostty theme installed to ${DESTDIR}${GHOSTTY_DIR}/Celestial"
}

uninstall_ghostty() {
  echo "Removing Ghostty terminal theme..."

  if [[ -f "${DESTDIR}${GHOSTTY_DIR}/Celestial" ]]; then
    rm -f "${DESTDIR}${GHOSTTY_DIR}/Celestial"
    echo "Removed ${DESTDIR}${GHOSTTY_DIR}/Celestial"
  else
    echo "Ghostty theme not found at ${DESTDIR}${GHOSTTY_DIR}/Celestial"
  fi
}

install_kitty() {
  echo "Installing Kitty terminal theme..."

  mkdir -p "${DESTDIR}${KITTY_DIR}"
  cp "${SRC_DIR}/extra/kitty/Celestial.conf" "${DESTDIR}${KITTY_DIR}/"
  echo "Kitty theme installed to ${DESTDIR}${KITTY_DIR}/Celestial.conf"

  if [[ "${UID}" -eq "${ROOT_UID}" ]]; then
    echo "Kitty does not read this folder. Include the file from your kitty.conf:"
    echo "  include ${KITTY_DIR}/Celestial.conf"
  fi
}

uninstall_kitty() {
  echo "Removing Kitty terminal theme..."

  if [[ -f "${DESTDIR}${KITTY_DIR}/Celestial.conf" ]]; then
    rm -f "${DESTDIR}${KITTY_DIR}/Celestial.conf"
    echo "Removed ${DESTDIR}${KITTY_DIR}/Celestial.conf"
  else
    echo "Kitty theme not found at ${DESTDIR}${KITTY_DIR}/Celestial.conf"
  fi

  remove_empty_share_dir kitty
}

install_halloy() {
  local theme_list=("${themes[@]}")

  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  echo "Installing Halloy IRC client themes..."

  mkdir -p "${DESTDIR}${HALLOY_DIR}"

  for theme in "${theme_list[@]}"; do
    local theme_name="${theme#-}"
    cp "${SRC_DIR}/extra/halloy/celestial-${theme_name}.toml" "${DESTDIR}${HALLOY_DIR}/"
    echo "  Installed celestial-${theme_name}.toml"
  done

  echo "Halloy themes installed to ${DESTDIR}${HALLOY_DIR}/"
  print_link_note Halloy halloy
  echo "Configure in your Halloy config.toml with: theme = \"celestial-<variant>\""
}

# Map a Celestial colour variant onto a two-mode extra's suffix. These extras
# have no Standard file, because Standard's dark chrome does not carry over to
# them (src/extra/ttk/render.sh and src/extra/spotifast/render.sh explain why),
# so Standard and Light both resolve to -light.
two_mode_suffix() {
  case "$1" in
    -dark) echo "-dark" ;;
    *) echo "-light" ;;
  esac
}

# The selected variants of a two-mode extra, one per line, such as sea-dark.
# Standard and Light share a file, so each variant is listed once.
two_mode_variants() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  local listed=()

  for theme in "${theme_list[@]}"; do
    for color in "${color_list[@]}"; do
      local variant
      variant="${theme#-}$(two_mode_suffix "${color}")"

      if [[ " ${listed[*]} " != *" ${variant} "* ]]; then
        listed+=("${variant}")
        echo "${variant}"
      fi
    done
  done
}

# A variant as words, so sea-dark becomes Sea Dark.
variant_title() {
  echo "$(capitalize "${1%%-*}") $(capitalize "${1#*-}")"
}

# A system-wide install stages themes the app does not read, so say where a
# user puts them. $1 is the app's name and $2 its config folder.
print_link_note() {
  if [[ "${UID}" -eq "${ROOT_UID}" ]]; then
    echo "$1 does not read this folder. Symlink or copy themes into ~/.config/$2/themes/"
  fi
}

# Remove an app's shared folder, then the shared folder itself, once empty.
# rmdir already leaves a folder that still has files, so its error is dropped.
remove_empty_share_dir() {
  rmdir "${DESTDIR}${SHARE_DIR}/$1" "${DESTDIR}${SHARE_DIR}" 2>/dev/null || true
}

install_ttk() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  echo "Installing Tk/ttk themes..."

  mkdir -p "${DESTDIR}${TTK_DIR}"

  cp "${SRC_DIR}/extra/ttk/celestial.tcl" "${DESTDIR}${TTK_DIR}/"
  cp "${SRC_DIR}/extra/ttk/pkgIndex.tcl" "${DESTDIR}${TTK_DIR}/"

  local installed=()

  for theme in "${theme_list[@]}"; do
    local theme_name="${theme#-}"

    for color in "${color_list[@]}"; do
      local suffix
      suffix="$(two_mode_suffix "${color}")"
      local variant="${theme_name}${suffix}"

      # Standard and Light both map to the -light theme; install it once.
      if [[ " ${installed[*]} " == *" ${variant} "* ]]; then
        continue
      fi
      installed+=("${variant}")

      cp "${SRC_DIR}/extra/ttk/celestial-${variant}.tcl" "${DESTDIR}${TTK_DIR}/"

      # The indicator artwork is shared with the GTK theme; copying it beside
      # the theme keeps the installed package self-contained and relocatable.
      # The GTK files carry a -dark suffix only for dark mode - the light
      # artwork is unsuffixed - so the asset suffix is not the theme suffix.
      local asset_suffix=""
      [[ "${suffix}" == "-dark" ]] && asset_suffix="-dark"

      mkdir -p "${DESTDIR}${TTK_DIR}/assets-${variant}"
      local asset
      for asset in checkbox-unchecked checkbox-checked checkbox-mixed \
                   checkbox-unchecked-insensitive checkbox-checked-insensitive \
                   checkbox-mixed-insensitive \
                   radio-unchecked radio-checked radio-mixed \
                   radio-unchecked-insensitive radio-checked-insensitive \
                   radio-mixed-insensitive; do
        cp "${SRC_DIR}/gtk/assets-${theme_name}/${asset}${asset_suffix}.png" \
           "${DESTDIR}${TTK_DIR}/assets-${variant}/"
      done

      echo "  Installed celestial-${variant}"
    done
  done

  echo "Tk/ttk themes installed to ${DESTDIR}${TTK_DIR}/"

  if [[ "${UID}" -ne "${ROOT_UID}" ]]; then
    echo "Per-user install: Tcl does not search \$HOME, so add this directory"
    echo "to TCLLIBPATH where your desktop session reads it. With systemd,"
    echo "GNOME, Plasma, and desktops started from GDM read"
    echo "  ~/.config/environment.d/celestial-ttk.conf:"
    echo "    TCLLIBPATH=${TTK_DIR}"
    echo "Other setups need it exported from ~/.xprofile (~/.xsessionrc for"
    echo "LightDM on Debian) or ~/.xinitrc; see src/extra/ttk/README.md."
    echo "Setting it in ~/.bashrc is not reliable; many login managers never read it."
    echo "Installing as root (sudo ./install.sh --ttk) needs none of this."
  fi

  echo "Then select a theme for all Tk apps with:"
  echo "  echo '*TkTheme: celestial-<variant>' | xrdb -merge -"
}

uninstall_ttk() {
  echo "Removing Tk/ttk themes..."

  if [[ -d "${DESTDIR}${TTK_DIR}" ]]; then
    rm -rf "${DESTDIR}${TTK_DIR}"
    echo "Removed ${DESTDIR}${TTK_DIR}/"
    echo "Any '*TkTheme: celestial-*' line in your X resources is left in place"
  fi
}

uninstall_halloy() {
  local theme_list=("${themes[@]}")

  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  echo "Removing Halloy IRC client themes..."

  for theme in "${theme_list[@]}"; do
    local theme_name="${theme#-}"
    if [[ -f "${DESTDIR}${HALLOY_DIR}/celestial-${theme_name}.toml" ]]; then
      rm -f "${DESTDIR}${HALLOY_DIR}/celestial-${theme_name}.toml"
      echo "  Removed celestial-${theme_name}.toml"
    fi
  done

  remove_empty_share_dir halloy
  echo "Halloy themes uninstalled."
}

install_spotifast() {
  echo "Installing Spotifast themes..."

  mkdir -p "${DESTDIR}${SPOTIFAST_DIR}"

  local variant

  for variant in $(two_mode_variants); do
    local file
    file="Celestial $(variant_title "${variant}").json"
    cp "${SRC_DIR}/extra/spotifast/${file}" "${DESTDIR}${SPOTIFAST_DIR}/"
    echo "  Installed ${file}"
  done

  echo "Spotifast themes installed to ${DESTDIR}${SPOTIFAST_DIR}/"
  print_link_note Spotifast spotifast
  echo "If Spotifast is running, run 'spotifast reload-themes' so it sees them"
  echo "Then select one under Settings > Appearance > Theme"
}

uninstall_spotifast() {
  echo "Removing Spotifast themes..."

  local variant

  for variant in $(two_mode_variants); do
    local file
    file="Celestial $(variant_title "${variant}").json"

    if [[ -f "${DESTDIR}${SPOTIFAST_DIR}/${file}" ]]; then
      rm -f "${DESTDIR}${SPOTIFAST_DIR}/${file}"
      echo "  Removed ${file}"
    fi
  done

  remove_empty_share_dir spotifast
  echo "Spotifast themes uninstalled."
}

install_sniffnet() {
  echo "Installing Sniffnet themes..."

  mkdir -p "${DESTDIR}${SNIFFNET_DIR}"

  local variant file

  for variant in $(two_mode_variants); do
    file="celestial-${variant}.toml"
    cp "${SRC_DIR}/extra/sniffnet/${file}" "${DESTDIR}${SNIFFNET_DIR}/"
    echo "  Installed ${file}"
  done

  echo "Sniffnet themes installed to ${DESTDIR}${SNIFFNET_DIR}/"
  echo "In Sniffnet, enter the full path to a theme under Settings > Style, for example:"
  echo "  ${SNIFFNET_DIR}/${file}"
}

uninstall_sniffnet() {
  echo "Removing Sniffnet themes..."

  local variant

  for variant in $(two_mode_variants); do
    local file="celestial-${variant}.toml"

    if [[ -f "${DESTDIR}${SNIFFNET_DIR}/${file}" ]]; then
      rm -f "${DESTDIR}${SNIFFNET_DIR}/${file}"
      echo "  Removed ${file}"
    fi
  done

  remove_empty_share_dir sniffnet
  echo "Sniffnet themes uninstalled."
}

# Telegram file names are the variant's words joined with hyphens.
telegram_file() {
  local title
  title="$(variant_title "$1")"
  echo "Celestial-${title// /-}.tdesktop-theme"
}

install_telegram() {
  echo "Installing Telegram Desktop themes..."

  mkdir -p "${DESTDIR}${TELEGRAM_DIR}"

  local variant file

  for variant in $(two_mode_variants); do
    file="$(telegram_file "${variant}")"
    cp "${SRC_DIR}/extra/telegram/${file}" "${DESTDIR}${TELEGRAM_DIR}/"
    echo "  Installed ${file}"
  done

  echo "Telegram Desktop themes installed to ${DESTDIR}${TELEGRAM_DIR}/"
  echo "Apply one by opening it with Telegram Desktop, for example:"
  echo "  xdg-open ${TELEGRAM_DIR}/${file}"
}

uninstall_telegram() {
  echo "Removing Telegram Desktop themes..."

  local variant

  for variant in $(two_mode_variants); do
    local file
    file="$(telegram_file "${variant}")"

    if [[ -f "${DESTDIR}${TELEGRAM_DIR}/${file}" ]]; then
      rm -f "${DESTDIR}${TELEGRAM_DIR}/${file}"
      echo "  Removed ${file}"
    fi
  done

  remove_empty_share_dir telegram
  echo "Telegram Desktop themes uninstalled."
}

install_copyq() {
  local theme_list=("${themes[@]}")
  local color_list=("${colors[@]}")

  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")
  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")

  echo "Installing CopyQ clipboard manager themes..."

  mkdir -p "${DESTDIR}${COPYQ_DIR}"

  for theme in "${theme_list[@]}"; do
    local theme_name="${theme#-}"
    for color in "${color_list[@]}"; do
      local color_name="${color#-}"
      if [[ -z "${color_name}" ]]; then
        # Install both light and dark for standard variant
        cp "${SRC_DIR}/extra/copyq/celestial-${theme_name}-light.ini" "${DESTDIR}${COPYQ_DIR}/"
        echo "  Installed celestial-${theme_name}-light.ini"
        cp "${SRC_DIR}/extra/copyq/celestial-${theme_name}-dark.ini" "${DESTDIR}${COPYQ_DIR}/"
        echo "  Installed celestial-${theme_name}-dark.ini"
        break  # Don't process light and dark again after standard
      else
        cp "${SRC_DIR}/extra/copyq/celestial-${theme_name}-${color_name}.ini" "${DESTDIR}${COPYQ_DIR}/"
        echo "  Installed celestial-${theme_name}-${color_name}.ini"
      fi
    done
  done

  echo "CopyQ themes installed to ${DESTDIR}${COPYQ_DIR}/"
}

uninstall_copyq() {
  local theme_list=("${themes[@]}")
  local color_list=("${colors[@]}")

  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")
  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")

  echo "Removing CopyQ clipboard manager themes..."

  for theme in "${theme_list[@]}"; do
    local theme_name="${theme#-}"
    for color in "${color_list[@]}"; do
      local color_name="${color#-}"
      if [[ -z "${color_name}" ]]; then
        # Remove both light and dark for standard variant
        if [[ -f "${DESTDIR}${COPYQ_DIR}/celestial-${theme_name}-light.ini" ]]; then
          rm -f "${DESTDIR}${COPYQ_DIR}/celestial-${theme_name}-light.ini"
          echo "  Removed celestial-${theme_name}-light.ini"
        fi
        if [[ -f "${DESTDIR}${COPYQ_DIR}/celestial-${theme_name}-dark.ini" ]]; then
          rm -f "${DESTDIR}${COPYQ_DIR}/celestial-${theme_name}-dark.ini"
          echo "  Removed celestial-${theme_name}-dark.ini"
        fi
        break  # Don't process light and dark again after standard
      else
        if [[ -f "${DESTDIR}${COPYQ_DIR}/celestial-${theme_name}-${color_name}.ini" ]]; then
          rm -f "${DESTDIR}${COPYQ_DIR}/celestial-${theme_name}-${color_name}.ini"
          echo "  Removed celestial-${theme_name}-${color_name}.ini"
        fi
      fi
    done
  done
}

install_sddm() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  echo "Installing SDDM login themes..."

  if [[ -z "${DESTDIR}" && "$UID" -ne "$ROOT_UID" ]]; then
    echo "SDDM themes install system-wide to ${SDDM_THEME_DIR}; run this with sudo (or set DESTDIR for packaging)"
    return
  fi

  mkdir -p "${DESTDIR}${SDDM_THEME_DIR}"

  local color theme theme_cap color_cap sddm_src sddm_dest sddm_bg
  for color in "${color_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      theme_cap="-$(capitalize "${theme#-}")"
      color_cap=""
      [[ -n "${color}" ]] && color_cap="-$(capitalize "${color#-}")"

      sddm_src="${SRC_DIR}/kde/sddm/Celestial${theme_cap}${color_cap}"
      sddm_dest="${DESTDIR}${SDDM_THEME_DIR}/Celestial${theme_cap}${color_cap}"
      [[ -d "${sddm_dest}" ]] && rm -rf "${sddm_dest}"
      cp -R "${sddm_src}" "${sddm_dest}"

      # Default the login background to the variant's global theme wallpaper.
      # The image is bundled into the theme because the greeter cannot read
      # user homes; picking another image in the KCM still overrides this
      # via theme.conf.user.
      case "${theme#-}" in
        sea) sddm_bg="sea/Sea-Bioluminescence.webp" ;;
        aliz) sddm_bg="aliz/Aliz-Temple.webp" ;;
        azul) sddm_bg="azul/Azul-Ice.webp" ;;
        pueril) sddm_bg="pueril/Pueril-Bamboo.webp" ;;
      esac
      if [[ -f "${SRC_DIR}/extra/backgrounds/${sddm_bg}" ]]; then
        cp "${SRC_DIR}/extra/backgrounds/${sddm_bg}" "${sddm_dest}/background.webp"
        # Written whole from the source copy, because sed -i takes a
        # different argument on the BSDs
        {
          sed 's/^type=color$/type=image/' "${sddm_src}/theme.conf"
          echo "background=${SDDM_THEME_DIR}/Celestial${theme_cap}${color_cap}/background.webp"
        } > "${sddm_dest}/theme.conf"
      fi

      echo "Installed ${sddm_dest}"
    done
  done
}

uninstall_sddm() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  echo "Removing SDDM login themes..."

  if [[ -z "${DESTDIR}" && "$UID" -ne "$ROOT_UID" ]]; then
    echo "SDDM themes are system-wide; run this with sudo"
    return
  fi

  # No filter: sweep the whole Celestial namespace
  if [[ ${#color_list[@]} -eq 0 && ${#theme_list[@]} -eq 0 ]]; then
    rm -rf "${DESTDIR}${SDDM_THEME_DIR}"/Celestial-*
    echo "Removed Celestial themes from ${DESTDIR}${SDDM_THEME_DIR}"
    return
  fi

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  local color theme theme_cap color_cap
  for color in "${color_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      theme_cap="-$(capitalize "${theme#-}")"
      color_cap=""
      [[ -n "${color}" ]] && color_cap="-$(capitalize "${color#-}")"

      rm -rf "${DESTDIR}${SDDM_THEME_DIR}/Celestial${theme_cap}${color_cap}"
      echo "Removed ${DESTDIR}${SDDM_THEME_DIR}/Celestial${theme_cap}${color_cap}"
    done
  done
}

install_zed() {
  local theme_list=("${themes[@]}")

  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  echo "Installing Zed editor themes..."

  mkdir -p "${DESTDIR}${ZED_DIR}"

  for theme in "${theme_list[@]}"; do
    local theme_name="${theme#-}"
    cp "${SRC_DIR}/extra/zed/celestial-${theme_name}.json" "${DESTDIR}${ZED_DIR}/"
    echo "  Installed celestial-${theme_name}.json"
  done

  echo "Zed themes installed to ${DESTDIR}${ZED_DIR}/"
  print_link_note Zed zed
}

uninstall_zed() {
  local theme_list=("${themes[@]}")

  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  echo "Removing Zed editor themes..."

  for theme in "${theme_list[@]}"; do
    local theme_name="${theme#-}"
    if [[ -f "${DESTDIR}${ZED_DIR}/celestial-${theme_name}.json" ]]; then
      rm -f "${DESTDIR}${ZED_DIR}/celestial-${theme_name}.json"
      echo "  Removed celestial-${theme_name}.json"
    fi
  done

  remove_empty_share_dir zed
}

link_theme() {
  local lcolor_list=("${lcolors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#lcolor_list[@]} -eq 0 ]] && lcolor_list=("${COLOR_VARIANTS[2]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[0]}")

  for lcolor in "${lcolor_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      link_libadwaita "${dest:-$DEST_DIR}" "${name:-$THEME_NAME}" "${theme}" "${lcolor}"
    done
  done
}

install_cursors() {
  echo "Installing Celestial cursor theme..."

  local cursor_dest="${DESTDIR}${CURSORS_DIR}/Celestial"
  local cursor_src="${SRC_DIR}/cursors/dist"

  # Remove old installation if it exists
  if [[ -d "${cursor_dest}" ]]; then
    rm -rf "${cursor_dest}"
  fi

  # Create destination directory
  mkdir -p "${cursor_dest}"

  # Copy cursor files
  cp -R "${cursor_src}"/* "${cursor_dest}/"

  echo "Celestial cursor theme installed to ${cursor_dest}"
}

uninstall_cursors() {
  echo "Removing Celestial cursor theme..."

  local cursor_dest="${DESTDIR}${CURSORS_DIR}/Celestial"

  if [[ -d "${cursor_dest}" ]]; then
    rm -rf "${cursor_dest}"
    echo "Celestial cursor theme removed."
  else
    echo "Celestial cursor theme is not installed."
  fi
}

install_theme() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  for color in "${color_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      install "${dest:-${DEST_DIR}}" "${name:-${THEME_NAME}}" "${theme}" "${color}"
    done
  done
}

uninstall_theme() {
  local color_list=("${colors[@]}")
  local theme_list=("${themes[@]}")

  [[ ${#color_list[@]} -eq 0 ]] && color_list=("${COLOR_VARIANTS[@]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[@]}")

  for color in "${color_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      uninstall "${dest:-$DEST_DIR}" "${name:-$THEME_NAME}" "${theme}" "${color}"
    done
  done
}

# Run one component's removal and record that a component was flagged.
remove_component() {
  "$1"
  echo -e "$2"
  component_removed='true'
}

if [[ "${remove:-}" == 'true' ]]; then
  if [[ "${libadwaita:-}" == 'true' ]]; then
    remove_component uninstall_link 'Remove libadwaita links...'
  fi

  if [[ "${kvantum:-}" == 'true' ]]; then
    remove_component uninstall_kvantum_themes 'Remove Kvantum themes...'
  fi

  if [[ "${alacritty:-}" == 'true' ]]; then
    remove_component uninstall_alacritty 'Remove Alacritty theme...'
  fi

  if [[ "${backgrounds:-}" == 'true' ]]; then
    remove_component uninstall_backgrounds 'Remove backgrounds...'
  fi

  if [[ "${copyq:-}" == 'true' ]]; then
    remove_component uninstall_copyq 'Remove CopyQ themes...'
  fi

  if [[ "${cursors:-}" == 'true' ]]; then
    remove_component uninstall_cursors 'Remove Celestial cursor theme...'
  fi

  if [[ "${foot:-}" == 'true' ]]; then
    remove_component uninstall_foot 'Remove foot theme...'
  fi

  if [[ "${ghostty:-}" == 'true' ]]; then
    remove_component uninstall_ghostty 'Remove Ghostty theme...'
  fi

  if [[ "${halloy:-}" == 'true' ]]; then
    remove_component uninstall_halloy 'Remove Halloy themes...'
  fi

  if [[ "${ttk:-}" == 'true' ]]; then
    remove_component uninstall_ttk 'Remove Tk/ttk themes...'
  fi

  if [[ "${kde:-}" == 'true' ]]; then
    remove_component uninstall_kde 'Remove KDE Plasma themes...'
  fi

  if [[ "${kitty:-}" == 'true' ]]; then
    remove_component uninstall_kitty 'Remove Kitty theme...'
  fi

  if [[ "${sddm:-}" == 'true' ]]; then
    remove_component uninstall_sddm 'Remove SDDM themes...'
  fi

  if [[ "${sniffnet:-}" == 'true' ]]; then
    remove_component uninstall_sniffnet 'Remove Sniffnet themes...'
  fi

  if [[ "${spotifast:-}" == 'true' ]]; then
    remove_component uninstall_spotifast 'Remove Spotifast themes...'
  fi

  if [[ "${telegram:-}" == 'true' ]]; then
    remove_component uninstall_telegram 'Remove Telegram Desktop themes...'
  fi

  if [[ "${zed:-}" == 'true' ]]; then
    remove_component uninstall_zed 'Remove Zed theme...'
  fi

  # With no component flags, -r means the GTK themes. A -g removal only
  # restores the GDM theme, which happens below.
  if [[ "${component_removed:-}" != 'true' && "${gdm:-}" != 'true' ]]; then
    uninstall_theme
  fi
elif [[ "${gdm:-}" != 'true' ]]; then
  install_theme

  if [[ "${libadwaita:-}" == 'true' ]]; then
    uninstall_link && link_theme
  fi

  # --kde already installs the Kvantum themes, so skip the duplicate pass
  if [[ "${kvantum:-}" == 'true' && "${kde:-}" != 'true' ]]; then
    install_kvantum_themes
  fi

  if [[ "${alacritty:-}" == 'true' ]]; then
    install_alacritty
  fi

  if [[ "${backgrounds:-}" == 'true' ]]; then
    install_backgrounds
  fi

  if [[ "${copyq:-}" == 'true' ]]; then
    install_copyq
  fi

  if [[ "${cursors:-}" == 'true' ]]; then
    install_cursors
  fi

  if [[ "${foot:-}" == 'true' ]]; then
    install_foot
  fi

  if [[ "${ghostty:-}" == 'true' ]]; then
    install_ghostty
  fi

  if [[ "${halloy:-}" == 'true' ]]; then
    install_halloy
  fi

  if [[ "${ttk:-}" == 'true' ]]; then
    install_ttk
  fi

  if [[ "${kde:-}" == 'true' ]]; then
    install_kde
  fi

  if [[ "${kitty:-}" == 'true' ]]; then
    install_kitty
  fi

  if [[ "${sddm:-}" == 'true' ]]; then
    install_sddm
  fi

  if [[ "${sniffnet:-}" == 'true' ]]; then
    install_sniffnet
  fi

  if [[ "${spotifast:-}" == 'true' ]]; then
    install_spotifast
  fi

  if [[ "${telegram:-}" == 'true' ]]; then
    install_telegram
  fi

  if [[ "${zed:-}" == 'true' ]]; then
    install_zed
  fi
fi

if [[ "${gdm:-}" == 'true' && "${remove:-}" != 'true' && "$UID" -eq "$ROOT_UID" ]]; then
  if [[ "${#gcolors[@]}" -gt 1 ]]; then
    echo -e 'Error: To install a gdm theme you can only select one color'
    exit 1
  fi

  if [[ "${#themes[@]}" -gt 1 ]]; then
    echo -e 'Error: To install a gdm theme you can only select one theme'
    exit 1
  fi

  echo -e "\nNOTICE: Only the GDM theme will be installed..."

  gcolor_list=("${gcolors[@]}")
  theme_list=("${themes[@]}")

  [[ ${#gcolor_list[@]} -eq 0 ]] && gcolor_list=("${COLOR_VARIANTS[2]}")
  [[ ${#theme_list[@]} -eq 0 ]] && theme_list=("${THEME_VARIANTS[0]}")

  for gcolor in "${gcolor_list[@]}"; do
    for theme in "${theme_list[@]}"; do
      install_gdm "${theme}" "${gcolor}"
    done
  done
fi

if [[ "${gdm:-}" == 'true' && "${remove:-}" == 'true' && "$UID" -eq "$ROOT_UID" ]]; then
  revert_gdm
fi

echo "Finished!..."
