# User configurable overrides for sketchybar-config
# Copy / edit this file or point SKETCHYBAR_CONFIG to an alternate path.
# All variables are optional; defaults are applied in sketchybarrc if unset.

# Width (in px) of the display notch reserved space
# Increase if music or other items are clipped near the notch
NOTCH_WIDTH=215

# Music title/subtitle info width (px)
MUSIC_INFO_WIDTH=100

# CPU graph update frequency (seconds)
CPU_UPDATE_FREQ=2

# Hide automatically menubar items (left click on logo)
MENUBAR_AUTOHIDE=true

# Included native menubar items
# Replace " " by "__" and query with `sketchybar --query default_menu_items`
MENU_CONTROLS=(
  "Control__Center,Bluetooth"
  "Control__Center,Wi-Fi"
)

# GITHUB Token path for notifications
GITHUB_TOKEN="~/.github_token"

# Color theme chosing and import
COLOR_SCHEME="catppuccin-mocha"
BAR_TRANSPARENCY=true
BAR_LOOK="plain" # <"plain"|"compact">
THEME_FILE_PATH="$HOME/.config/sketchybar/themes/theme.sh"

# Force a specific window manager
WINDOW_MANAGER="yabai"
