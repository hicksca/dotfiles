# dotfiles

Personal dev machine configuration managed with Nix and home-manager.

## Structure

This repository holds my NixOS and home-manager configuration, along with a Neovim configuration that does not depend on Nix.

```
.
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

## Neovim setup

Neovim reads its configuration from `~/.config/nvim`, so link that path to the repository copy:

```bash
mkdir -p ~/.config
ln -s ~/code/github.com/hicksca/dotfiles/main/config/nvim ~/.config/nvim
```

## License

See [LICENSE](LICENSE)
