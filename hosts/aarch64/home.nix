{ config, pkgs, ... }:

{
  home.username = "sage";
  home.homeDirectory = "/home/sage";
  home.stateVersion = "25.05";

  # Packages
  home.packages = with pkgs; [
    neovim
    unzip
    zip
    gh
    tmux  # Terminal multiplexer with scrollback support
    (st.overrideAttrs (oldAttrs: {
      # Patch st to use point-based font size (DPI-aware scaling) and launch with tmux
      postPatch = oldAttrs.postPatch or "" + ''
        # Change from pixelsize (absolute) to size (DPI-aware points)
        # 10pt will scale: ~30px @ 288 DPI (retina), ~12.5px @ 120 DPI (ultrawide)
        sed -i 's/pixelsize=[0-9]*/size=10/g' config.def.h

        # Configure st to launch tmux-smart script by default
        sed -i 's|char \*shell = .*|char *shell = "/bin/sh";|g' config.def.h
        sed -i 's|char \*utmp = .*|char *utmp = NULL;|g' config.def.h
      '';
    }))
    feh
    nsxiv  # Modern image viewer for wallpaper picker
    (polybar.override { i3Support = true; })
    pywal
    bc
    direnv
    nodejs_22
    claude-code
    fastfetch
    rofi
    lazygit
    maim
    xclip
    docker
    docker-compose
    ripgrep
    rustup
    thunar
    haskellPackages.greenclip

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
    azure-cli
    terraform
    vscode
    gemini-cli
    trivy
    bandit

    # Custom scripts
    (pkgs.writeScriptBin "nix-init" (builtins.readFile ../../dotfiles/scripts/nix-init))
  ];

  # Xresources for HiDPI scaling
  home.file.".Xresources".source = ./.Xresources;

  # Neovim config
  home.file.".config/nvim/init.lua".source = ../../dotfiles/nvim/init.lua;
  home.file.".config/nvim/lua" = {
    source = ../../dotfiles/nvim/lua;
    recursive = true;
  };

  # Wallpapers
  home.file."wallpapers" = {
    source = ../../dotfiles/wallpapers;
    recursive = true;
  };

  # i3 config (aarch64-specific)
  home.file.".config/i3/config".source = ./i3config;

  # Polybar config
  home.file.".config/polybar/config.ini".source = ../../dotfiles/polybar/config.ini;
  home.file.".config/polybar/launch.sh" = {
    source = ../../dotfiles/polybar/launch.sh;
    executable = true;
  };

  # Tmux config
  home.file.".tmux.conf".source = ../../dotfiles/tmux/tmux.conf;

  # Pywal tmux template
  home.file.".config/wal/templates/colors-tmux.conf".source = ../../dotfiles/wal/templates/colors-tmux.conf;

  # Pywal i3 template
  home.file.".config/wal/templates/colors-i3.conf".source = ../../dotfiles/wal/templates/colors-i3.conf;

  # Scripts
  home.file.".config/scripts/tmux-smart.sh" = {
    source = ../../dotfiles/scripts/tmux-smart.sh;
    executable = true;
  };
  home.file.".config/scripts/wallpaper.sh" = {
    source = ../../dotfiles/scripts/wallpaper.sh;
    executable = true;
  };
  home.file.".config/scripts/dmenu_wal.sh" = {
    source = ../../dotfiles/scripts/dmenu_wal.sh;
    executable = true;
  };
  home.file.".config/scripts/wallpaper_picker.sh" = {
    source = ../../dotfiles/scripts/wallpaper_picker.sh;
    executable = true;
  };
  home.file.".config/scripts/scratchpad.sh" = {
    source = ../../dotfiles/scripts/scratchpad.sh;
    executable = true;
  };
  home.file.".config/scripts/set_dpi.sh" = {
    source = ../../dotfiles/scripts/set_dpi.sh;
    executable = true;
  };
  home.file.".config/scripts/lock.sh" = {
    source = ../../dotfiles/scripts/lock.sh;
    executable = true;
  };

  # nsxiv key handler for wallpaper picker (makes Enter select and quit)
  home.file.".config/nsxiv/exec/key-handler" = {
    source = ../../dotfiles/nsxiv/exec/key-handler;
    executable = true;
  };

  # Greenclip config
  home.file.".config/greenclip.toml" = {
    source = ../../dotfiles/greenclip.toml;
    force = true;
  };

  # lightChanger - syncs Tapo lights with pywal colors
  home.file."lightChanger/set_light.py" = {
    source = ../../dotfiles/lightChanger/set_light.py;
    executable = true;
  };
  home.file.".config/scripts/rofi_wal.sh" = {
    source = ../../dotfiles/scripts/rofi_wal.sh;
    executable = true;
  };

  # Git
  programs.git = {
    enable = true;
    userName = "Will Fort";
    userEmail = "willf@williamfort.click";
    extraConfig = {
      credential.helper = "store";
    };
  };

  # Zsh
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "git"
        "sudo"
        "history"
      ];
    };

    initExtra = ''
      # Auto-launch tmux with smart session management
      if command -v tmux &> /dev/null && [ -z "$TMUX" ] && [ -z "$TMUX_SKIP" ]; then
        exec ~/.config/scripts/tmux-smart.sh
      fi

      # Apply pywal colors to new terminal instances
      (cat ~/.cache/wal/sequences 2>/dev/null &)

      fastfetch

      # Copy command output to clipboard
      copyclip() {
        "$@" | xclip -selection clipboard
      }

      # Open clipboard image in feh
      clipimg() {
        local tmp="/tmp/clipimg_$$.png"
        xclip -selection clipboard -t image/png -o > "$tmp" && feh "$tmp"
        rm -f "$tmp"
      }
    '';

    shellAliases = {
      ll = "ls -la";
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos-config#nixos-arm";
      config = "nvim ~/nixos-config";
      tempinstall = "nix-shell -p";
    };
  };

  # Picom compositor
  services.picom = {
    enable = true;
    backend = "xrender";
    vSync = true;
    settings = {
      unredir-if-possible = false;
      use-damage = false;  # Helps prevent window artifacts when switching/resizing
      # Opacity rules - 85 = 85% opaque (15% transparent)
      opacity-rule = [
        "85:class_g = 'st-256color'"  # st terminal - mostly transparent
        "85:class_g = 'st'"            # st terminal (alternative class name)
        "100:class_g = 'firefox'"      # Keep browsers opaque
        "100:class_g = 'chromium'"     # Keep browsers opaque
      ];
    };
  };

  # lightChanger systemd service - syncs Tapo lights with pywal colors
  systemd.user.services.light-changer = {
    Unit = {
      Description = "Set Tapo lights to pywal colour";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };
    Service = {
      Type = "oneshot";
      ExecStartPre = "/usr/bin/env sleep 0.5";
      ExecStart = "${config.home.homeDirectory}/lightChanger/set_light.py";
      RemainAfterExit = false;
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  systemd.user.paths.light-changer = {
    Unit = {
      Description = "Watch pywal colors.json for changes";
    };
    Path = {
      PathModified = "${config.home.homeDirectory}/.cache/wal/colors.json";
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  # Tmux color updater systemd service - reloads tmux when pywal colors change
  systemd.user.services.tmux-colors = {
    Unit = {
      Description = "Reload tmux colors from pywal";
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.tmux}/bin/tmux source-file ${config.home.homeDirectory}/.tmux.conf";
      RemainAfterExit = false;
    };
  };

  systemd.user.paths.tmux-colors = {
    Unit = {
      Description = "Watch pywal tmux colors for changes";
    };
    Path = {
      PathModified = "${config.home.homeDirectory}/.cache/wal/colors-tmux.conf";
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  # Neovim color updater systemd service - reloads nvim when pywal colors change
  systemd.user.services.nvim-colors = {
    Unit = {
      Description = "Reload neovim colors from pywal";
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.procps}/bin/pkill -USR1 nvim'";
      RemainAfterExit = false;
    };
  };

  systemd.user.paths.nvim-colors = {
    Unit = {
      Description = "Watch pywal neovim colors for changes";
    };
    Path = {
      PathModified = "${config.home.homeDirectory}/.cache/wal/colors-wal.vim";
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  # Let Home Manager manage itself
  programs.home-manager.enable = true;
}
