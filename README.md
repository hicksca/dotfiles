# dotfiles

Personal dev machine configuration managed with Nix and home-manager.

## Structure

This repository holds my NixOS and home-manager configuration, along with a Neovim configuration that does not depend on Nix.

```
.
├── bootstrap.sh          # Links the configuration into place
├── config/
│   └── nvim/             # Neovim configuration
├── configuration.nix     # NixOS system configuration
├── home-manager/         # home-manager configuration for user cah
│   └── cah-home-manager.nix
├── hosts/
│   └── gort.nix          # Settings for one specific machine
├── LICENSE
└── README.md
```

## What's configured

`configuration.nix` is the system-level NixOS configuration, kept generic so it can be shared between machines. It imports the home-manager configuration from the `home-manager/` folder, so a normal system rebuild applies both. It also imports `/etc/nixos/local.nix` when that file exists, which is where machine-specific settings come in.

`home-manager/` holds the per-user configuration, including my shell setup, which uses zsh.

`hosts/` holds settings that only make sense on one machine, named after that machine's hostname. `hosts/gort.nix` swaps the left Alt and Super keys on the ThinkPad's internal keyboard only, using a udev hwdb entry that matches that keyboard, so external keyboards are unaffected.

`config/nvim/` is a plain Neovim configuration that works on any machine with Neovim installed, with or without Nix. It indents with 4 spaces, keeps undo history across sessions, shows line numbers in code files but not prose, and creates missing parent directories when saving a file to a new path. It also keeps the background transparent so the terminal's own background shows through, reapplying this whenever a colorscheme is loaded.

## Setup

Run `bootstrap.sh` from the worktree you want to link, normally `main`:

```bash
./bootstrap.sh
```

On NixOS it links `configuration.nix` into `/etc/nixos`, and if `hosts/<hostname>.nix` exists for the current machine it links that file as `/etc/nixos/local.nix`. Both of these need `sudo`. On every system it links `config/nvim` to `~/.config/nvim`. Existing files are moved aside with a `.bak` timestamp suffix instead of being overwritten, and the script can be run again at any time. After linking on NixOS, rebuild the system to apply the configuration.

## License

See [LICENSE](LICENSE)
