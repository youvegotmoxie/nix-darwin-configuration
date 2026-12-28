{
  config,
  lib,
  ...
}: let
  cfg = config.extras.homebrew;
in {
  # Use Homebrew for things not working with nixpkgs on macOS
  homebrew = {
    enable = true;
    enableZshIntegration = true;
    global = {
      autoUpdate = true;
    };
    onActivation = {
      upgrade = true;
      cleanup = "zap";
      extraFlags = ["--force"];
      extraEnv = {
        # https://docs.brew.sh/Manpage#environment
        # https://docs.brew.sh/Tap-Trust
        HOMEBREW_NO_ANALYTICS = "1";
        HOMEBREW_NO_ENV_HINTS = "1";
        HOMEBREW_NO_REQUIRE_TAP_TRUST = "1";
      };
    };
    taps =
      [
        "youvegotmoxie/homebrew-tap"
      ]
      ++ lib.optionals cfg.laptopOnly.enable [
        "anomalyco/tap"
      ]
      ++ lib.optionals cfg.workOnly.enable [
        "skyhook-io/tap"
      ];
    brews =
      [
        "mole"
      ]
      ++ lib.optionals cfg.laptopOnly.enable [
        "anomalyco/tap/opencode-v2"
      ]
      ++ lib.optionals cfg.personalOnly.enable [
        "ffmpeg"
        "yt-dlp"
      ]
      ++ lib.optionals cfg.workOnly.enable [
        "argocd"
        "helm-ls"
        "skyhook-io/tap/radar"
      ];
    casks =
      [
        "alcove"
        "betterdisplay"
        "font-monaspice-nerd-font"
        "font-noto-sans-symbols-2"
        "ghostty"
        "orbstack"
        "raycast"
        "timemachinestatus"
        "youvegotmoxie/homebrew-tap/omlx"
      ]
      ++ lib.optionals cfg.laptopOnly.enable [
        "anomalyco/tap/hex"
        "codexbar"
        "fluidvoice"
        "zed"
      ]
      ++ lib.optionals cfg.miniOnly.enable [
        "osaurus"
        "tailscale-app"
      ]
      ++ lib.optionals (cfg.laptopOnly.enable && cfg.personalOnly.enable) [
        "lightcraft"
      ]
      ++ lib.optionals cfg.workOnly.enable [
        "aptakube"
        "obsidian"
        "thaw"
        "transcribex"
      ];
    masApps =
      {
        "Strongbox Password Manager" = 897283731;
        "Xcode" = 497799835;
        "Amphetamine" = 937984704;
        "Refined GitHub" = 1519867270;
        "Vimari" = 1480933944;
        "StopTheMadness Pro" = 6471380298;
        "Wipr 2" = 1662217862;
        "Dark Reader for Safari" = 1438243180;
        "Raycast Companion" = 6738274497;
        "SponsorBlock for Safari" = 1573461917;
      }
      // lib.optionalAttrs (cfg.laptopOnly.enable && cfg.personalOnly.enable) {
        "Budget Flow Expense Tracker" = 1640091876;
        "Trovelo: Private Trip Planner" = 6760258252;
      }
      // lib.optionalAttrs cfg.workOnly.enable {
        "AWS Extend Switch Roles" = 1592710340;
      };
  };
}
