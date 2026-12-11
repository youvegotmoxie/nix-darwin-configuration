{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.zshConfig;
  extras = config.extras.extraPackages;
  # Needed for Zed to prevent routing loops
  proxy = "localhost,127.0.0.1,192.168.1.87,192.168.1.180";
in {
  config = {
    home.sessionVariables = {
      "NO_PROXY" = proxy;
      "no_proxy" = proxy;
    };
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      history = {
        expireDuplicatesFirst = true;
        saveNoDups = true;
        findNoDups = true;
        ignoreAllDups = true;
        size = 100000;
      };
      oh-my-zsh = {
        enable = true;
        plugins =
          [
            "docker"
            "git"
            "git-auto-fetch"
            "git-extras"
            "vi-mode"
          ]
          ++ (lib.optionals extras.macOnly.enable [
            "macos"
          ])
          ++ (lib.optionals cfg.workAliases.enable
            [
              "aws"
              "gcloud"
              "helm"
              "kubectl"
              "terraform"
            ]);
      };
      shellAliases =
        {
          cat = "bat --paging=never --style=plain";
          cp = "cp -v";
          grep = "ugrep --color=auto";
          history = "history -E";
          kubectl = "kubecolor";
          lg = "lazygit";
          ln = "ln -v";
          man = "batman";
          mkdir = "mkdir -v";
          mv = "mv -v";
          nix = "nix --option access-tokens github.com=$(gh auth token)";
          nomsh = "nom-shell";
          rm = "rm -v";
          sudo = "nocorrect sudo";
          tldr = "nocorrect tldr";
          tree = "eza --icons --tree --group-directories-first";
          watch = "viddy";
          ytdl = "yt-dlp";
        }
        // (lib.optionalAttrs cfg.workAliases.enable {
          # Work only aliases
          dive = "docker run -it --rm  -v /var/run/docker.sock:/var/run/docker.sock wagoodman/dive";
          btcm = "better-commits";
          oc = "opencode";
          properties-converter = "python ~/bitbucket/platops/platops-utils/bin/properties-converter.py";
          renovate = "docker run --rm -v $(pwd):/usr/src/app -e LOG_LEVEL=debug renovate/renovate --platform=local --dry-run=lookup --repository-cache=enabled";
        });
      # initContent is injected before shellAliases
      initContent = lib.mkOrder 1000 ''
        source ${config.home.homeDirectory}/.zsh.d/func.sh
        # Do it this way because we can't guarantee sops-nix will have populated this
        # secret symlink since these are added during login
        if [ -f ${config.home.homeDirectory}/.creds.d/gh_token ]; then
          export GH_TOKEN="$(cat ${config.home.homeDirectory}/.creds.d/gh_token)"
        fi
        if [ -f ${config.home.homeDirectory}/.creds.d/brave_api_key ]; then
          export BRAVE_API_KEY="$(cat ${config.home.homeDirectory}/.creds.d/brave_api_key)"
        fi
        if [ -f ${config.home.homeDirectory}/.creds.d/raycast_mcp_token ]; then
          export RAYCAST_MCP_TOKEN="$(cat ${config.home.homeDirectory}/.creds.d/raycast_mcp_token)"
        fi
        if [ -n "$REX_BIN_DIR" ]; then
          export PATH="$REX_BIN_DIR:$PATH"
        fi
      '';
      sessionVariables =
        {
          "GIT_AUTO_FETCH_INTERVAL" = 300;
          "TERM" = "xterm-256color";
          "PATH" = "${config.home.homeDirectory}/.local/bin:$PATH";
          # Needed for rustc
          "RUST_SRC_PATH" = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
          "NO_PROXY" = proxy;
          "no_proxy" = proxy;
        }
        // lib.optionalAttrs extras.macOnly.enable {
          "SUPERWHISPER_SETTINGS" = "${config.home.homeDirectory}/superwhisper/settings/settings.json";
        }
        // lib.optionalAttrs cfg.ssh.enable {
          "SSH_AUTH_SOCK" = "${cfg.ssh.socketPath}";
        };
    };
    # Setup command-not-found shell integration with nix-locate
    programs.nix-index.enable = true;
  };
}
