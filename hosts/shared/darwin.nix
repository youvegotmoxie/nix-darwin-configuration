{
  pkgs,
  lib,
  inputs,
  mainUser,
  system,
  config,
  ...
}: let
  omlxMemory = config.extras.gpuMemory;
in {
  imports = [./homebrew.nix];

  # Supplied by the mkDarwinHost factory
  nixpkgs.hostPlatform = lib.mkDefault system;
  system.stateVersion = 5;
  system.primaryUser = "${mainUser}";
  # Workaround for https://github.com/nix-darwin/nix-darwin/issues/1817
  documentation.enable = false;
  system.tools.darwin-uninstaller.enable = false;

  users.users.${mainUser} = {
    home = "/Users/${mainUser}";
    shell = pkgs.zsh;
    packages = [
      pkgs.gnused
      pkgs.gnutar
    ];
  };

  # System environment and packages
  environment = {
    systemPackages = with pkgs; [
      home-manager
      inputs.nil.packages.${system}.nil
      inputs.strace-macos.packages.${system}.default
      libfido2
      nixd
      python314
      python314Packages.pip
      reattach-to-user-namespace
      shellcheck
      uutils-coreutils-noprefix
    ];
    pathsToLink = ["/share/zsh"];
  };

  # Auto upgrade nix package and the daemon service.
  nix = {
    enable = true;
    optimise.automatic = true;
    gc = {
      automatic = true;
      options = "--delete-older-than 30d";
      interval = {
        Weekday = 1;
        Hour = 7;
        Minute = 30;
      };
    };
    settings = {
      "extra-experimental-features" = [
        "nix-command"
        "flakes"
      ];
    };
    extraOptions = ''
      extra-platforms = x86_64-darwin aarch64-darwin
      min-free = ${toString (100 * 1024 * 1024)}
      max-free = ${toString (1024 * 1024 * 1024)}
    '';
  };

  # Allow non-free packages
  nixpkgs.config.allowUnfree = true;

  # Create /etc/zshrc that loads the nix-darwin environment.
  programs.zsh = {
    enable = true;
  };

  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToEscape = true;
  };

  # Sudo auth with TouchID
  # The override for pam_reattach is to support Tmux sessions with TouchID over SSH
  security.pam.services.sudo_local = {
    enable = true;
    touchIdAuth = true;
    watchIdAuth = true;
    reattach = true;
  };

  # Configure the dock, trackpad, appearance, and Finder
  system.defaults = {
    screencapture.location = "/Users/${mainUser}/Desktop/screenshots";
    menuExtraClock.Show24Hour = true;
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      AppleShowScrollBars = "WhenScrolling";
    };
    finder = {
      FXRemoveOldTrashItems = true;
      ShowStatusBar = true;
      ShowPathbar = true;
    };
    trackpad = {
      Clicking = true;
      TrackpadRotate = true;
      TrackpadRightClick = true;
      TrackpadPinch = true;
      TrackpadThreeFingerDrag = true;
      TrackpadThreeFingerHorizSwipeGesture = 2;
      TrackpadThreeFingerVertSwipeGesture = 2;
      TrackpadTwoFingerDoubleTapGesture = true;
      TrackpadTwoFingerFromRightEdgeSwipeGesture = 3;
    };
    dock = {
      magnification = true;
      minimize-to-application = true;
      show-process-indicators = true;
      show-recents = false;
      # Show only open applications in the dock
      static-only = true;
    };
  };

  networking = {
    applicationFirewall.enable = false;
  };

  # Set sysctl to increase addressable GPU memory for oMLX
  launchd.agents.sysctl-omlx = {
    serviceConfig = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        "sudo sysctl iogpu.wired_limit_mb=${omlxMemory}"
      ];
      RunAtLoad = true;
      ProcessType = "Background";
    };
  };
}
