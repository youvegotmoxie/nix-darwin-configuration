{
  pkgs,
  lib,
  config,
  ...
}: let
  rex-shell-progress = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "rex-shell-progress";
    version = "c13fc96489dece9171fa81f42b4f463acd87de54";
    src = pkgs.fetchFromGitHub {
      owner = "bayoudhi";
      repo = finalAttrs.pname;
      rev = finalAttrs.version;
      sha256 = "sha256-NB88sa0WRNE2Sa9a9sYvuVTuv2kIweOLc5uGxfQJCYM=";
    };
    installPhase = ''
      runHook preInstall
      install -d 0755 $out/share/zsh
      install -m 0755 shell/rex-shell-progress.zsh $out/share/zsh/rex-shell-progress.zsh
      runHook postInstall
    '';
  });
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
          # Disabled until I can fork and rework this to not be annoying
          # source ${rex-shell-progress}/share/zsh/rex-shell-progress.zsh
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
        // lib.optionalAttrs cfg.ssh.enable {
          "SSH_AUTH_SOCK" = "${cfg.ssh.socketPath}";
        };
    };
    # Setup command-not-found shell integration with nix-locate
    programs.nix-index.enable = true;
  };
}
