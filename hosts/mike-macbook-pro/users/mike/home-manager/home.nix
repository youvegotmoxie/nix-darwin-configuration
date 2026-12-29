{config, ...}: {
  imports = [
    # shared modules in root of hosts dir
    ../../../../shared/software
    # Per host modules
    ./software
  ];

  # Configure SSH agent socket
  zshConfig = {
    ssh.socketPath = "${config.home.homeDirectory}/.gnupg/S.gpg-agent.ssh";
  };

  # Scope this to home-manager for opencode.nix
  extras.homebrew = {
    laptopOnly.enable = true;
  };

  # See shared/software/sops.nix for Launchd configuration
  # if secrets are needed outside of the shell environment
  sops = {
    defaultSopsFile = ./secrets/secrets.yaml;
    secrets.gh_token = {
      path = "${config.home.homeDirectory}/.creds.d/gh_token";
      mode = "0600";
    };
    secrets.brave_api_key = {
      path = "${config.home.homeDirectory}/.creds.d/brave_api_key";
      mode = "0600";
    };
    secrets.raycast_mcp_token = {
      path = "${config.home.homeDirectory}/.creds.d/raycast_mcp_token";
      mode = "0600";
    };
  };

  home = {
    stateVersion = "25.05";
  };
}
