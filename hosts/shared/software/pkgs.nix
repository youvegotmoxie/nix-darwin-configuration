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

  superwhisper-cli = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "superwhisper-cli";
    version = "0.2.0";

    src = pkgs.fetchurl {
      url = "https://github.com/superultrainc/superwhisper-cli-release/releases/download/v${finalAttrs.version}/superwhisper-v${finalAttrs.version}-macos-universal.tar.gz";
      sha256 = "1ac70b9b0505b0b878799e9f9e4a3c273fdbded0486c532266253fbab6c7acb8";
    };

    sourceRoot = ".";
    dontBuild = true;
    # Preserve the upstream universal binary and its code signature.
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 superwhisper "$out/bin/superwhisper"
      runHook postInstall
    '';

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      "$out/bin/superwhisper" --version
      "$out/bin/superwhisper" transcribe --help
      runHook postInstallCheck
    '';

    meta = {
      description = "Command-line access to Superwhisper transcription history and app controls";
      homepage = "https://superwhisper.com/docs/get-started/cli";
      license = lib.licenses.unfree;
      mainProgram = finalAttrs.pname;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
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
          sops
          yubikey-manager
        ])
        ++ (lib.optionals cfg.appleSiliconOnly.enable [
          macmon
          superwhisper-cli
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
