{
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (pkgs) stdenv fetchurl;
in
{
  home-manager.users.cah = {
    home.stateVersion = "23.11";

    # List your user-specific packages here
    home.packages = with pkgs; [
      ghostty
      discord
      vicinae
      gnomeExtensions.vicinae
      # Tools
      kubectl
    ];

    dconf.settings = {
      # Enable GNOME Shell extensions (this list replaces the whole setting)
      "org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = [
          "clipboard-indicator@tudmotu.com"
          "tilingshell@ferrarodomenico.com"
          pkgs.gnomeExtensions.vicinae.extensionUuid
        ];
      };

      # Register the custom shortcuts with GNOME
      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae/"
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae-clipboard/"
        ];
      };

      # Super + Space toggles the Vicinae launcher
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae" = {
        name = "Vicinae";
        command = "vicinae vicinae://toggle";
        binding = "<Super>space";
      };

      # Super + Shift + C opens Vicinae clipboard history
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae-clipboard" = {
        name = "Vicinae Clipboard History";
        command = "vicinae vicinae://launch/clipboard/history";
        binding = "<Super><Shift>c";
      };

      # Release Super+Space from GNOME's keyboard layout switcher
      "org/gnome/desktop/wm/keybindings" = {
        switch-input-source = [ ];
        switch-input-source-backward = [ ];
      };

      # Default terminal (legacy GNOME key)
      "org/gnome/desktop/default-applications/terminal" = {
        exec = "ghostty";
        exec-arg = "-e";
      };
    };

    # Default terminal for xdg-terminal-exec (Ctrl+Alt+T on current GNOME)
    xdg.configFile."xdg-terminals.list".text = ''
      com.mitchellh.ghostty.desktop
    '';

    programs.vicinae = {
      enable = true;
      systemd.enable = true;
    };

    # Git configuration
    programs.git = {
      enable = true;
      settings = {
        user.name = "hicksca";
        user.email = "carl@hicksca.dev";

        user.signingKey = "C83049ADDA3BE9F6";
        commit.gpgSign = true;

        alias.co = "checkout";
        alias.br = "branch";
        alias.ci = "commit";
        alias.st = "status";

        init.defaultBranch = "main";
        push.autoSetupRemote = true;

      };
    };

    # Tmux configuration
    programs.tmux = {
      enable = true;
      extraConfig = ''
        # Clear space for preferred bindings
        unbind n     # next window
        unbind w     # choose window interactively
        unbind %     # split vertically
        unbind '"'   # split horizontally

        # Larger scrollback history
        set -g history-limit 100000

        # Mouse support (helpful on a laptop)
        set -g mouse on

        # Start window and pane numbering at 1 rather than 0
        set -g base-index 1
        setw -g pane-base-index 1

        # Split panes with | and -, keeping the current directory
        bind | split-window -h -c "#{pane_current_path}"
        bind - split-window -v -c "#{pane_current_path}"

        # Window management: n renames, w opens a new window in the current directory
        bind n command-prompt "rename-window '%%'"
        bind w new-window -c "#{pane_current_path}"
      '';
    };

    home.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      TERMINAL = "ghostty";
    };

    # Shell configuration
    programs.zsh = {
      enable = true;
      autocd = true;
      defaultKeymap = "emacs";
      shellAliases = {
        nv = "nvim";
      };
      dirHashes = {
        dots = "$HOME/.config";
        code = "$HOME/code";
        gh = "$HOME/code/github.com";
      };
      initContent = ''
        	PROMPT='%n : %~ > '
            export GPG_TTY=$(tty)
      '';
    };

    # SSH key management
    home.file.".ssh/id_ed25519" = {
      source = "/home/cah/.ssh/id_ed25519";
    };

    home.file.".ssh/id_ed25519.pub" = {
      source = "/home/cah/.ssh/id_ed25519.pub";
    };

    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings."github.com" = {
        HostName = "github.com";
        User = "git";
        IdentityFile = "~/.ssh/github";
        AddKeysToAgent = "yes";
      };
    };

    # Ensure GPG_TTY is set correctly
    home.sessionVariables.GPG_TTY = "xterm-256color";

  };
}
