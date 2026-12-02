{
  pkgs,
  lib,
  config,
  ...
}: {
  home.file = lib.mkMerge [
    # Common dotfiles
    {
      ".rustup/settings.toml".source = ../dots/rustup_settings.toml;
      ".vimrc".source = ../dots/dot_vimrc;
      ".zsh.d/func.sh".source = ../dots/func.sh;
    }
    # macOS specific dotfiles
    (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      ".config/mole/whitelist".source = ../dots/mole_whitelist;
      ".config/mole/purge_paths".source = ../dots/mole_purge_paths;
      ".config/mole/whitelist_optimize".source = ../dots/mole_whitelist_optimize;
      ".config/raycast/ai/providers.yaml".source = ../dots/raycast_providers.yaml;
      "Library/Application Support/com.mitchellh.ghostty/config".source = ../dots/ghostty_config;
      ".config/rex/init.lua".source = ../dots/rex_init.lua;
      ".config/yt-dlp/config".source = ../dots/yt_dlp_config;
    })
    # Apple Silicon specific dotfiles
    (lib.mkIf config.extras.extraPackages.appleSiliconOnly.enable {
      ".config/macmon.json".source = ../dots/macmon.json;
    })
  ];
}
