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
├── LICENSE
└── README.md
```

## What's configured

`configuration.nix` is the system-level NixOS configuration for the host gort. It imports the home-manager configuration from the `home-manager/` folder, so a normal system rebuild applies both.

`home-manager/` holds the per-user configuration, including my shell setup, which uses zsh.

`config/nvim/` is a plain Neovim configuration that works on any machine with Neovim installed, with or without Nix. It indents with 4 spaces, keeps undo history across sessions, shows line numbers in code files but not prose, and creates missing parent directories when saving a file to a new path. It also keeps the background transparent so the terminal's own background shows through, reapplying this whenever a colorscheme is loaded.

## Setup

Run `bootstrap.sh` from the worktree you want to link, normally `main`:

```bash
./bootstrap.sh
```

On NixOS it links `configuration.nix` and `home-manager/cah-home-manager.nix` into `/etc/nixos`, which needs `sudo`. On every system it links `config/nvim` to `~/.config/nvim`. Existing files are moved aside with a `.bak` timestamp suffix instead of being overwritten, and the script can be run again at any time. After linking on NixOS, rebuild the system to apply the configuration.

## License

See [LICENSE](LICENSE)
