{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "nixos-arm";
  networking.networkmanager.enable = true;

  # Time and locale
  time.timeZone = "Europe/London";

  # Display and desktop
  services.xserver.enable = true;
  services.xserver.xkb.layout = "gb";
  services.xserver.videoDrivers = [ "modesetting" ];
  services.displayManager.defaultSession = "none+i3";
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
      dmenu
      i3status
      i3lock-color
      xss-lock
    ];
  };

  # QEMU/SPICE guest integration
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  # SPICE user session agent (i3 doesn't auto-start this like GNOME/KDE)
  systemd.user.services.spice-vdagent = {
    description = "SPICE VDAgent user session agent";
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.spice-vdagent}/bin/spice-vdagent -x";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  # Auto-resize display on UTM window resize (i3 doesn't handle DRM hotplug)
  services.udev.extraRules = ''
    ACTION=="change", KERNEL=="card[0-9]*", SUBSYSTEM=="drm", RUN+="${pkgs.writers.writeBash "x-resize" ''
      export DISPLAY=:0
      export XAUTHORITY=/home/sage/.Xauthority
      ${pkgs.xorg.xrandr}/bin/xrandr --output Virtual-1 --auto
    ''}"
  '';

  # Services
  services.openssh.enable = true;

  # Users
  users.users.sage = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" ];
    initialPassword = "changeme";
  };

  # System-wide programs
  programs.zsh.enable = true;

  # Firefox with extensions
  programs.firefox = {
    enable = true;
    policies = {
      ExtensionSettings = {
        "tridactyl.vim@cmcaine.co.uk" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/tridactyl-vim/latest.xpi";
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
    st
    spice-vdagent
    xorg.xrandr
    (sddm-astronaut.override { embeddedTheme = "astronaut"; })
  ];

  # Environment variables
  environment.sessionVariables = {
    TERMINAL = "st";
    # Let Qt apps auto-scale based on DPI (set dynamically by set_dpi.sh)
    QT_AUTO_SCREEN_SCALE_FACTOR = "1";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "25.05";
}
