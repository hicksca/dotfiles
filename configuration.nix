{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      /etc/nixos/hardware-configuration.nix
      <home-manager/nixos>
      ./home-manager/cah-home-manager.nix
    ]
    ++ lib.optional (builtins.pathExists /etc/nixos/local.nix) /etc/nixos/local.nix;


  # Kernal settings
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices."luks-2247a3ec-2387-4931-8361-0a30531e6cf0".device = "/dev/disk/by-uuid/2247a3ec-2387-4931-8361-0a30531e6cf0";
  networking.hostName = "gort";
  networking.domain = "local.hicksca.dev";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable passwordless sudo for wheel group
  security.sudo.wheelNeedsPassword = false;
  
  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.

  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  # sound.enable = true; // removed in 25.05
  # hardware.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.cah = {
    isNormalUser = true;
    description = "Carl H";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "docker"];
        packages = with pkgs; [
      git
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    neovim
    tmux
    curl
    wget
    tree
    htop
    mosh
    openssl
    gnupg
    hut
    # computer related stuff
    chromium
    ladybird
    gnome-tweaks
    gnome-browser-connector
    slack
    tailscale
  ];

  services.tailscale.enable = true;
  
  programs.zsh.enable = true;

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
    pinentryPackage = pkgs.pinentry-gnome3;
  };

  virtualisation.docker = {
    enable = true;
    package = pkgs.docker;
  };

  system.stateVersion = "23.11";

}
