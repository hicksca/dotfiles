# dotfiles

Personal dev machine configuration managed with Nix and home-manager.

## Structure

This worktree currently holds only the NixOS system configuration and the home-manager configuration for my user.

```
.
├── configuration.nix     # NixOS system configuration
├── home-manager/         # home-manager configuration for user cah
│   └── cah-home-manager.nix
├── LICENSE
└── README.md
```

## What's configured

`configuration.nix` is the system-level NixOS configuration for the host gort. It imports the home-manager configuration from the `home-manager/` folder, so a normal system rebuild applies both.

`home-manager/` holds the per-user configuration, including my shell setup, which uses zsh.

## License

See [LICENSE](LICENSE)
