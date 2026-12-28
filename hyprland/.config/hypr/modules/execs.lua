hl.on("hyprland.start", function()
	hl.exec_cmd("sudo scxctl start --sched lavd --args performance")
	hl.exec_cmd("uwsm app hypridle")
	hl.exec_cmd("uwsm app wl-clip-persist --clipboard regular")
	hl.exec_cmd("uwsm app awww-daemon")
	hl.exec_cmd("QS_NO_RELOAD_POPUP=1 uwsm app -- qs")
	hl.exec_cmd("uwsm app -- sh -c 'until qs ipc call lockScreen lock; do sleep 0.1; done'")
	hl.exec_cmd("dbus-update-activation-environment --systemd --all")
end)

hl.on("hyprland.shutdown", function()
	hl.exec_cmd("uwsm stop")
end)

local home = os.getenv("HOME")
local xdg = os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"

hl.env(
	"XDG_DATA_DIRS",
	xdg .. ":/var/lib/flatpak/exports/share" .. ":" .. home .. "/.local/share/flatpak/exports/share"
)
