{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "sagetop";
  networking.networkmanager.enable = true;
  
  # Bluetooth
  hardware.bluetooth.enable = true;
  
  # Time and locale
  time.timeZone = "Europe/London";

  # Lid close: suspend (locks via xss-lock)
  services.logind.lidSwitch = "suspend";

  # Security
  security.rtkit.enable = true;

  # Audio (PipeWire)
  hardware.alsa.enablePersistence = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
    wireplumber.extraConfig."50-default-source-volume" = {
      "wireplumber.settings" = {
        "device.routes.default-source-volume" = 0.10;
      };
    };
  };

  # Display and desktop
  services.xserver.enable = true;
  services.xserver.xkb.layout = "gb";
  services.displayManager.defaultSession = "none+i3";
  services.blueman.enable = true;
  services.displayManager.sddm = {
    enable = true;
    theme = "sddm-astronaut-theme";
    extraPackages = [
      (pkgs.sddm-astronaut.override { embeddedTheme = "astronaut"; })
    ];
  };

  services.xserver.windowManager.i3 = {
    enable = true;
    package = pkgs.i3;
    extraPackages = with pkgs; [
      rofi
      i3lock-color
      kitty
      dex
      xss-lock
      networkmanagerapplet
    ];
  };

  # Avahi (mDNS for AirPlay discovery)
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    publish = {
      enable = true;
      userServices = true;
    };
  };

  # Firewall
  networking.firewall.enable = false;

  # Services
  services.tailscale.enable = false;

  # Docker
  virtualisation.docker.enable = true;

  # Users
  users.users.sage = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "audio" "docker" ];
    initialPassword = "changeme";
    packages = with pkgs; [
      tree
    ];
  };

  # System-wide programs
  programs.zsh.enable = true;

  # Firefox with Tridactyl extension
  programs.firefox = {
    enable = true;
    policies = {
      ExtensionSettings = {
        "tridactyl.vim@cmcaine.co.uk" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tridactyl-vim/latest.xpi";
          installation_mode = "force_installed";
        };
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
      };
    };
  };

  # System packages
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    xfce.thunar
    (sddm-astronaut.override { embeddedTheme = "astronaut"; })
    pamixer
    playerctl
    pavucontrol
    alsa-utils
    brightnessctl
    ripgrep
    uxplay
    rustup

    # Dev tools
    python3
    gcc
    gnumake
    cmake
    pkg-config
    openssl
    dotnet-sdk
    go
    jdk
    gdb
    valgrind
    strace
    terraform
    azure-cli
  ];

  # Environment variables
  environment.sessionVariables = {
    TERMINAL = "kitty";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "25.05";
}
