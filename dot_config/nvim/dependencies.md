# Neovim system dependencies (Arch Linux)

The following dependencies are managed by `pacman`. Mason manages language servers and formatters listed in the Neovim configuration.

```sh
sudo pacman -S neovim git jq curl fd ripgrep make gcc cmake python nodejs npm unzip tar xclip wl-clipboard nerd-fonts-jetbrains-mono qt6-declarative
```

## Purpose

- `neovim`: target editor; Neovim 0.13 or newer is required for `vim.pack`.
- `git`: plugin and package management.
- `jq`: JSON tooling used by shell integrations and configuration workflows.
- `curl`, `tar`, `unzip`: package and plugin download support.
- `fd`, `ripgrep`: Telescope and search integrations.
- `make`, `gcc`, `cmake`: native build tools for C/C++ and optional plugin components.
- `python`: Python runtime support.
- `nodejs`, `npm`: Node-based language tooling and Copilot runtime support.
- `xclip`, `wl-clipboard`: system clipboard providers for X11 and Wayland.
- `nerd-fonts-jetbrains-mono`: JetBrains Mono Nerd Font for UI and devicons.
- `qt6-declarative`: provides `qmlls` and `qmlformat` at `/usr/lib/qt6/bin/`.

## Mason-managed tools

Mason installs the configured language servers and formatters automatically:

- Language servers: `ts_ls`, `basedpyright`, `cssls`, `bashls`, `clangd`, `marksman`, `jls`, `lua_ls`
- Formatters: Prettier, Ruff, shfmt, StyLua, clang-format
- Tree-sitter CLI: `tree-sitter-cli`

QML uses the system-provided `qmlls` and `qmlformat` from `qt6-declarative`, not Mason.

Additional tools may appear in `:Mason`; the Mason tool installer keeps the configuration above synchronized.
