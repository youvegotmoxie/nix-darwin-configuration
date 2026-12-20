{
  pkgs,
  config,
  lib,
  ...
}: let
  # Package shell scripts
  ssh-proxy = pkgs.writeShellScriptBin "ssh-proxy" (
    builtins.readFile ../scripts/sshproxy.sh
  );
  tilt-connect = pkgs.writeShellScriptBin "tilt-connect" (
    builtins.readFile ../scripts/tilt-connect.sh
  );
  blame-line-pretty = pkgs.writeShellScriptBin "blame-line-pretty" (
    builtins.readFile ../scripts/blame-line-pretty.sh
  );
  git-hunk = pkgs.writeShellScriptBin "git-hunk" (
    builtins.readFile ../scripts/git-hunk.sh
  );
  gpg-push-pull-keys = pkgs.writeShellScriptBin "gpg-push-pull-keys" (
    builtins.readFile ../scripts/gpg-push-pull-keys.sh
  );
  rex-task = pkgs.writeShellScriptBin "rex-task" (
    builtins.readFile ../scripts/rex-task.sh
  );

  # Not available in nixpkgs
  claws = pkgs.buildGoLatestModule (finalAttrs: {
    pname = "claws";
    version = "0.18.1";
    src = pkgs.fetchFromGitHub {
      owner = "clawscli";
      repo = finalAttrs.pname;
      tag = "v${finalAttrs.version}";
      hash = "sha256-MLue+r2zv8c20ihZ0sshvFv78kqNXlyS/d69lRNfsdQ=";
    };
    # This fails tests due to using `/homeless-shelter/.` Google buildroot nonsense
    doCheck = false;
    vendorHash = "sha256-Ef/2Xs15E5noUYJk2J9k48g0kfTPB6v+D9uUHdOyya0=";
    meta = {
      description = "A TUI for AWS resource management";
      homepage = "https://github.com/clawscli/claws";
      license = lib.licenses.mit;
      mainProgram = finalAttrs.pname;
    };
  });

  # nixpkgs version is very outdated
  macmon = pkgs.rustPlatform.buildRustPackage (finalAttrs: {
    pname = "macmon";
    version = "0.12.3";
    src = pkgs.fetchFromGitHub {
      owner = "vladkens";
      repo = finalAttrs.pname;
      tag = "v${finalAttrs.version}";
      hash = "sha256-8zrOtCTxD/4IUILctUmNqYWDO431ILcJxo7xSNo8lOQ=";
    };
    cargoHash = "sha256-/uAyMQqmBgF90klK9T3sLIp6HTxoizcBbdqWES/ieeQ=";
    checkFlags = [
      "--skip=procs::tests::ps_rows_are_reused_until_the_next_run"
      "--skip=procs::tests::samples_current_process"
      "--skip=procs::tests::an_exec_shows_on_the_next_sample"
    ];
    doInstallCheck = true;
    nativeInstallCheckInputs = [pkgs.versionCheckHook];
    meta = {
      description = "Sudoless performance monitoring for Apple Silicon processors";
      homepage = "https://github.com/vladkens/macmon";
      license = lib.licenses.mit;
      mainProgram = finalAttrs.pname;
      platforms = ["aarch64-darwin"];
    };
  });

  cfg = config.extras.extraPackages;
in {
  config = {
    home = {
      packages = with pkgs;
        [
          bat
          bat-extras.batman
          delta
          fd
          findutils
          gawk
          gh
          jq
          nix-output-monitor
          p7zip
          pinentry-tty
          prek
          ripgrep
          shfmt
          smartmontools
          tldr
          ugrep
          viddy
          yq
          # Scripts
          blame-line-pretty
          git-hunk
          gpg-push-pull-keys
        ]
        ++ (lib.optionals (!cfg.minimal.enable) [
          alejandra
          cmake
          jdk21_headless
          lazydocker
          nerd-fonts.monaspace
          nodejs_26
          noto-fonts
          rustup
        ])
        ++ (lib.optionals cfg.macOnly.enable [
          pam-reattach
          rex-task
          sops
          yubikey-manager
        ])
        ++ (lib.optionals cfg.appleSiliconOnly.enable [
          macmon
        ])
        ++ (lib.optionals cfg.workOnly.enable [
          (pkgs.google-cloud-sdk.withExtraComponents [google-cloud-sdk.components.gke-gcloud-auth-plugin])
          act
          ansible
          ansible-lint
          awscli2
          claws
          eks-node-viewer
          go
          kubernetes-helm
          krew
          kubecolor
          kubectl
          kubectx
          kubent
          ssm-session-manager-plugin
          stern
          wget
          # Scripts
          ssh-proxy
          tilt-connect
        ]);
    };
  };
}
