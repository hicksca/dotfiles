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

    dconf.settings =
      let
        ws = builtins.genList (i: toString (i + 1)) 9;
        forWs = f: builtins.listToAttrs (map f ws);
      in
      {
        # Enable GNOME Shell extensions (this list replaces the whole setting)
        "org/gnome/shell" = {
          disable-user-extensions = false;
          enabled-extensions = [
            "clipboard-indicator@tudmotu.com"
            "tilingshell@ferrarodomenico.com"
            pkgs.gnomeExtensions.vicinae.extensionUuid
          ];
        };

        # Super+Shift+P opens the screenshot UI (Print still works);
        # release Super+1..9 from GNOME's pinned-app launchers
        "org/gnome/shell/keybindings" = {
          show-screenshot-ui = [
            "Print"
            "<Super><Shift>p"
          ];
        }
        // forWs (n: {
          name = "switch-to-application-${n}";
          value = [ ];
        });

        # Register the custom shortcuts with GNOME
        "org/gnome/settings-daemon/plugins/media-keys" = {
          custom-keybindings = [
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae/"
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/vicinae-clipboard/"
            "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ghostty/"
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

        # Super + T opens Ghostty
        "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/ghostty" = {
          name = "Ghostty";
          command = "ghostty";
          binding = "<Super>t";
        };

        # Release Super+Space from GNOME's keyboard layout switcher;
        # Super+N switches workspace, Super+Shift+N moves the focused window there,
        # Super+Shift+Left/Right moves the focused window to the adjacent workspace
        "org/gnome/desktop/wm/keybindings" = {
          switch-input-source = [ ];
          switch-input-source-backward = [ ];

          move-to-workspace-left = [ "<Super><Shift>Left" ];
          move-to-workspace-right = [ "<Super><Shift>Right" ];

          # These own Super+Shift+Left/Right by default; shift them to add Ctrl
          move-to-monitor-left = [ "<Super><Shift><Control>Left" ];
          move-to-monitor-right = [ "<Super><Shift><Control>Right" ];
        }
        // forWs (n: {
          name = "switch-to-workspace-${n}";
          value = [ "<Super>${n}" ];
        })
        // forWs (n: {
          name = "move-to-workspace-${n}";
          value = [ "<Super><Shift>${n}" ];
        });

        # Fixed set of 4 workspaces so Super+N always maps to workspace N
        "org/gnome/mutter" = {
          dynamic-workspaces = false;
        };
        "org/gnome/desktop/wm/preferences" = {
          num-workspaces = 4;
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

        # Worktrees: git wa <name> [base] adds ../<name> on a new branch
        # off base (default main). git wd <name> removes that worktree and
        # its local branch only; nothing here touches a remote.
        alias.wl = "worktree list";
        alias.wa = ''!f() { root=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)"); base=main; [ -n "$2" ] && base=$2; git worktree add "$root/$1" -b "$1" "$base"; }; f'';
        alias.wd = ''!f() { root=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)"); case "$PWD" in "$root/$1"|"$root/$1"/*) echo "run this from another worktree" >&2; return 1;; esac; git worktree remove "$root/$1" && git branch -d "$1"; }; f'';

        init.defaultBranch = "main";
        push.autoSetupRemote = true;
      };

      # Per-directory settings; edit the contents to taste
      includes = [
        {
          condition = "gitdir:~/code/github.com/hicksca/";
          contents.user.email = "carl@hicksca.dev";
        }
        {
          condition = "gitdir:~/code/tangled.org/hicksca.dev/";
          contents.user.email = "carl@hicksca.dev";
        }
      ];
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
        hicksca = "$HOME/code/github.com/hicksca";
        "hicksca.dev" = "$HOME/code/tangled.org/hicksca.dev";
      };
      initContent = ''
        PROMPT='%n : %~ > '
        export GPG_TTY=$(tty)

        # Remote URL for repo $1, chosen by the current directory
        _repo_url() {
          case $PWD in
            $HOME/code/github.com/hicksca|$HOME/code/github.com/hicksca/*)
              print -r -- "git@github.com:hicksca/$1" ;;
            $HOME/code/tangled.org/hicksca.dev|$HOME/code/tangled.org/hicksca.dev/*)
              print -r -- "hicksca.dev@tangled.org:hicksca.dev/$1" ;;
            *)
              print -u2 "no remote rule for $PWD"; return 1 ;;
          esac
        }

        # gclone <repo>: bare clone in <repo>/.bare plus a worktree for
        # the default branch, remote picked from the current directory
        gclone() {
          local name=$1 url branch
          url=$(_repo_url "$name") || return
          git clone --bare "$url" "$name/.bare" || return
          echo "gitdir: ./.bare" > "$name/.git"
          git -C "$name" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
          git -C "$name" fetch origin
          branch=$(git -C "$name" symbolic-ref --short HEAD)
          git -C "$name" worktree add "$branch" "$branch"
          git -C "$name/$branch" branch --set-upstream-to="origin/$branch"
        }

        # gorigin <repo>: add origin to the current repo for <repo>
        gorigin() {
          local url
          url=$(_repo_url "$1") || return
          git remote add origin "$url"
        }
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

  };
}
