-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")

hl.env("EDITOR", "nvim")
hl.env("TERMINAL", "kitty -1")

hl.env("XCURSOR_THEME", "breeze_cursors")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "breeze_cursors")
hl.env("HYPRCURSOR_SIZE", "24")

hl.env("__NV_DISABLE_EXPLICIT_SYNC", "1")
hl.env("NVD_BACKEND", "direct")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("__NV_PRIME_RENDER_OFFLOAD", "1")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

local home = os.getenv("HOME")
local xdg = os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"

hl.env(
	"XDG_DATA_DIRS",
	xdg .. ":/var/lib/flatpak/exports/share" .. ":" .. home .. "/.local/share/flatpak/exports/share"
)
