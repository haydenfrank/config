# AGENTS.md

## Repository scope and workflow

- This repository is `haydenfrank/config`, a symlink-oriented Linux dotfiles repository.
- Never edit files outside this repository.
- Commit after each validated, working change. Keep commits focused and include a clear message.
- Treat `git commit` as a local operation. Push to GitHub only when the user explicitly requests it.
- Ask before installing packages, dependencies, or system tools.
- Preserve unrelated user changes; do not reset, discard, or rewrite existing work.
- Prefer the repository's existing structure and configuration style over introducing new tooling.
- After completing a change, add durable repository-specific knowledge learned during
  the task to this file before finishing, and validate and commit that update.

## Available skills

- **customize-cloud-agent:** Use when configuring the Copilot cloud agent, setup steps, runners, or preinstalled tools.
- **github-pr-media:** Use when adding screenshots, diagrams, recordings, or other media to a GitHub pull request or comment.
- **pr-stack:** Use when creating, splitting, extending, restacking, rebasing, or landing dependent pull request stacks.

## Quickshell and QtQml documentation

- **Quickshell:** Use the official documentation at
  https://quickshell.org/docs/v0.3.2/ for the usage guide, QML language
  overview, layout guidance, and Quickshell type definitions. Prefer the
  repository's existing patterns when the documentation and local code differ.
- **Qt QML:** Use the Qt 6 module documentation at
  https://doc.qt.io/qt-6/qtqml-index.html for QML language semantics,
  JavaScript integration, object and property systems, and QML type behavior.
- **Qt Quick:** Use https://doc.qt.io/qt-6/qtquick-index.html for visual
  types, layouts, animations, models, and views used by Quickshell interfaces.

## Task triggers and change checks

- Treat prompts beginning with `keybinds:` as requests to change a keybinding.
- Before changing a keybinding, search all relevant repository configs and inspect
  live bindings with `hyprctl binds` when Hyprland is running.
- Hyprland keybindings live in `hyprland/.config/hypr/modules/keybinds.lua`;
  preserve the existing `hl.bind(...)` and `hl.dsp` style when editing them.
- The Bluetooth manager shortcut uses `bluedevil-wizard` as the repository's
  Bluetooth settings entry point.
- For a keybinding change, identify the existing action rather than duplicating
  it, replace only its key unless the user requests an action change, and verify
  the live binding after reload.
- Check for conflicts across Hyprland, Fish, Kitty, Quickshell, Rofi,
  and other affected tools. Report conflicts or uncertain global/application
  shortcuts before making a risky change.
- After every edit, run `git diff --check` and the smallest relevant validation
  command. For Hyprland changes, use `hyprctl reload` followed by
  `hyprctl configerrors` when the compositor is available.
- Do not commit until the relevant validation passes. Report failed or skipped
  checks explicitly.
- When a GitHub update is requested, commit the validated change first, then
  push the intended branch to its configured remote.

## Hyprland reference

Use the official Hyprland wiki for configuration syntax and current behavior:

- https://wiki.hypr.land/
- https://wiki.hypr.land/Configuring/
- https://wiki.hypr.land/Configuring/Variables/

Prefer the repository's existing Hyprland patterns over examples from older
documentation.

The Lua keybinding helper uses `{ release = true }` for actions that should run
when a key is released rather than pressed.

## Quickshell reference

- The Wi-Fi menu uses `Quickshell.Networking` in a focused `PanelWindow` overlay;
  open it with `qs ipc call wifi toggle`, scan through `WifiDevice.scannerEnabled`,
  and connect with `Network.connect()` or `WifiNetwork.connectWithPsk()`. Use
  SF Pro Text labels and four-bar indicators for network signal strength.
  Show the connected Wi-Fi SSID and rounded signal percentage as `SSID (XX%)`
  in the same SF Pro Text style as other bar dropdowns on hover; hide it while
  the selector is open.
  Show Connect/Disconnect and Forget inline on the selected network row; hover
  and keyboard selection control it without resizing the selector. Initialize
  `ListView.currentIndex` to -1 and animate the inline action buttons. Keep
  connection status in a fixed-height row and enable Forget only for saved
  networks. Put password entry inline in its network row; Enter submits it and
  Escape cancels it. Use a sibling `Text` for a `TextInput` placeholder;
  `TextInput` has no `placeholderText` property. Lock selection to the prompted
  network and call `TextInput.forceActiveFocus()` when its editor appears.
- Quickshell inherits the KDE Qt platform theme (`QT_QPA_PLATFORMTHEME=kde` in
  `hyprland/.config/hypr/modules/env.lua`), so configure its icon theme through
  `[Icons] Theme=` in `qt/.config/kdeglobals`; GTK icon settings do not select
  the Qt theme. Workspace app icons use Wayland app IDs, so add substitutions
  in `components/Services/AppSearch.qml` for window classes that differ from
  their desktop-entry IDs.
- Desktop notifications use `Quickshell.Services.Notifications.NotificationServer`
  in `quickshell/.config/quickshell/components/Bar/modules/Notifications.qml`;
  do not reintroduce SwayNC for notification delivery.
- Capture `Hyprland.focusedMonitor` when each notification arrives and store its
  screen name. Render per-screen `PanelWindow` variants so existing notifications
  stay on their arrival monitor when focus changes.
- Resolve notification app icon names with `Quickshell.iconPath`, use
  `AppSearch.guessIcon` only when it resolves to a real icon, and omit the icon
  item when no icon is available.
- Notification popups fade after 10 seconds, then call `notification.expire()`.
- The combined Quickshell entrypoint lives at
  `quickshell/.config/quickshell/shell.qml`; it owns the desktop modules and
  the lock screen in `quickshell/.config/quickshell/components/Lock/`. Keep
  `hypridle.conf` pointed at its `lockScreen` IPC handler rather than launching
  a second locker process.
- Hyprland starts Quickshell asynchronously; `hyprland/.config/hypr/modules/execs.lua`
  retries `qs ipc call lockScreen lock` until the `lockScreen` IPC handler is ready,
  so the shell starts locked.
- Render identical password inputs on every session-lock surface and keep them
  interactive, so typing works regardless of which screen receives keyboard
  focus.
- Keep the lock password text shared at the shell root so masked input mirrors
  across every lock surface; clear it when submitting authentication.
- Quickshell uses the repository-local `password` PAM session under
  `quickshell/.config/quickshell/pam.d/`, which runs `pam_unix`.
- Automatically focus the password inputs when the session lock becomes secure;
  render the same field layout and power controls on every lock surface.
- Reassert password-input focus while the session lock remains active; resuming
  from sleep can clear input focus without changing the lock state.
- The wallpaper selector is exposed through the Quickshell `wallpaper` IPC target;
  bar entry points should call `qs ipc call wallpaper toggle` instead of duplicating selector UI.
- Show the wallpaper selector in a fixed-size overlay `PanelWindow` on the
  focused monitor; animate contents without resizing the bar surface. Hide the
  original bar on that monitor while open, and start the opaque outer frame at
  the bar's exact bounds so it morphs into the selector without a duplicate pill.
  Use `ExclusionMode.Ignore`, not `exclusiveZone: 0`, so the overlay ignores the
  bar's reserved area; verify with `hyprctl layers` that its y-position is 0.
  Size the selector to one horizontal row from the model count, cap visible
  wallpapers at four, then scroll horizontally; keep a single outer frame, omit
  the title, description, and count badge, and inset the image row by 12 px.
  On left/right
  movement, calculate whether the selected item is outside the viewport and
  animate `contentX` to reveal it; avoid
  `positionViewAtIndex` for keyboard scrolling because it jumps immediately.
  Use a `WheelHandler` to map wheel deltas to the same animated horizontal
  offset. Give only that overlay exclusive keyboard focus while open; Enter
  selects and Escape dismisses. Copy selected wallpapers to
  `~/Pictures/Wallpapers/active_wallpaper` before running Matugen against that
  path, matching the Hyprland wallpaper selector. Launch Matugen with
  `Quickshell.execDetached()` rather than wrapping it in `setsid -f` from a
  tracked `Process`; this keeps detached hook execution independent of process
  stdio and shell lifecycle.
- Locking should display the screen immediately; keep the opacity animation only
  for transitioning after the wallpaper is ready and fading out after
  successful authentication.
- Wait for the lock wallpaper image to be ready before displaying each
  session-lock surface, so its black background is not shown during loading.
- The lock wallpaper uses `QtQuick.Effects.MultiEffect` with a hidden source
  item so the rendered background stays blurred without duplicating a sharp image.
- `components/Lock/Lockscreen.qml` instantiates `qs.config.Colors` directly for
  lockscreen colors; keep color-role bindings there instead of passing individual
  colors through `shell.qml`.
- The battery hover popup in `components/Bar/modules/BatteryPopup.qml` displays
  three circular Shapes gauges: GPU temperature/usage, CPU temperature/usage,
  and memory used/storage capacity. Break each ring on the right and place its
  secondary readings inside that opening. Keep gauge positions fixed and the
  repeater model static so changing readings do not shift or flash them; use
  title-case labels. Show CPU temperature, memory percentage, uptime, and battery
  as values below the divider. Read CPU and memory counters from procfs; use
  `sensors`, `nvidia-smi`, and `df` opportunistically for telemetry, showing an
  unavailable marker when a temperature or GPU usage reading is unavailable.
  Style gauges with shell color roles and match other bar dropdown text: bold
  Medium SF Pro Text at 16 px in `colors.on_surface_variant`.
- The corner mascot lives in `components/CornerMinion/CornerMinion.qml` and is
  mounted by `shell.qml`; it follows the focused monitor, stays on the lower-right
  overlay layer, and exposes `qs ipc call minion toggle` and `minion fire`. Super+H
  toggles it through `hyprland/.config/hypr/modules/keybinds.lua`. It starts hidden,
  rotates Deadlock tips in a chat bubble, pops up every 30 seconds through
  `popUpTimer`, and hides after 30 seconds through `hideTimer`. While visible,
  the character repeats a bob-and-sway dance through `danceAnimation`, raises
  both arms, and performs a 360-degree spin. Each popup rotates through a local
  PNG in `components/CornerMinion/assets/`. `Super+H` toggles `root.enabled`;
  disabling it stops the popup, hide, dance, autofire, and laser timers.

## Stack

- **Desktop/session:** Hyprland, Hyprlock, Hypridle, systemd user services
- **Shell and CLI:** Fish, Starship, Zoxide, Tmux, NVM, Eza, FD, Pyroclear
- **Terminal/editor:** Kitty and Neovim
- **Desktop UI:** Quickshell, Rofi
- **Theming:** Matugen, GTK 3/4, KDE/Kvantum, Spicetify
- **Utilities:** btop and Fastfetch
- **Desktop integration:** MIME associations and `.desktop` launchers

## Layout

Top-level directories are deployable packages whose contents mirror paths below `$HOME`:

| Directory | Managed content |
| --- | --- |
| `btop/` | btop configuration and Matugen theme |
| `fastfetch/` | Fastfetch configuration and image |
| `fish/` | Fish config, functions, completions, plugins, and tmux integration |
| `gtk/` | GTK 3/4 settings, CSS, assets, and bookmarks |
| `hyprland/` | Hyprland Lua modules, Hyprlock, Hypridle, scripts, and systemd target |
| `kitty/` | Kitty configuration, scripts, and themes |
| `matugen/` | Matugen configuration, templates, and post-processing scripts |
| `mimeapps/` | MIME associations, Neovim desktop entry, and local launcher |
| `neovim/` | Modular Neovim Lua configuration and plugin lockfile |
| `qt/` | KDE globals and Kvantum theme configuration |
| `quickshell/` | `DynamicGlacier`, `new`, and `og` Quickshell shells |
| `rofi/` | Rofi configuration, colors, and Wi-Fi menu |
| `spicetify/` | Spotify configuration and themes |
| `starship/` | Starship prompt configuration |

Most package roots are linked into `~/.config`. Kitty uses per-file links under
`~/.config/kitty`; `kdeglobals`, the Hyprland systemd target, the Neovim desktop
entry, and local helper scripts are also linked individually.

## Theming and generated files

Matugen is the source of generated colors. Its configuration is at
`matugen/.config/matugen/config.toml` and writes runtime output to Hyprland,
Hyprlock, Kitty, GTK, Kvantum, Spicetify, Rofi, Neovim, btop, and both
the `new` and `og` Quickshell configurations.

Generated color files are ignored by Git. Change the corresponding template in
`matugen/.config/matugen/templates/` rather than hand-editing generated output.
Spicetify's Matugen hook must run `spicetify apply` when Spotify is closed; when
it is open, run `spicetify refresh --no-restart` and reload the Spotify page over
Chrome DevTools Protocol on port 9222. The Hyprland launcher enables this port.
GTK portal dark-mode behavior follows `gtk-application-prefer-dark-theme` in both
GTK settings files; keep it enabled when the configured GTK theme is dark.
Qt portal helpers inherit theme variables from the systemd user environment, so
Hyprland startup must update systemd activation environment as well as D-Bus.
Recent xdg-desktop-portal-hyprland versions use Hyprtoolkit for the screen-share
picker; keep its Matugen-generated `hyprtoolkit.conf` template in sync with the
desktop palette.

## Reload commands

Run commands from the repository or through their linked `$HOME` paths:

```sh
# Hyprland configuration
hyprctl reload

# Generate wallpaper-driven colors
matugen image /path/to/wallpaper

# Kitty theme
kitty +kitten themes --reload-in=all Matugen

# Neovim color reload for running instances
pkill -SIGUSR1 nvim

# Restart the current Fish session
exec fish
```

For Neovim plugin or Lua-structure changes, restart Neovim instead of relying on
the color-reload signal. Restart the active Quickshell shell after changing its
QML structure.

`AppSearch.iconPathForApp` checks explicit aliases, desktop entries, normalized
names, then fuzzy-matches the app ID against desktop-entry names and icons. It
returns a verified theme icon path or an empty string. Workspace icons use the
repository-local SVG when resolution fails; notification icons stay hidden.
