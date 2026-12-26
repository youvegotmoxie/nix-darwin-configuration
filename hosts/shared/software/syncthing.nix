{
  config,
  lib,
  ...
}: let
  home = config.home.homeDirectory;

  simpleVersioning = {
    type = "simple";
    params = {
      keep = "10";
      cleanoutDays = "30";
    };
  };

  # Create a Syncthing folder configuration with the given parameters
  # Saves a bunch of repetition since the folder configuration is mostly the same for each folder
  mkSyncthingFolder = {
    suffix,
    id,
    label ? id,
    devices ? config.extras.syncthingTarget,
    versioning ? false,
    ignorePatterns ? [],
  }:
    {
      path = "${home}/${suffix}";
      inherit id label devices;
    }
    // lib.optionalAttrs versioning {versioning = simpleVersioning;}
    // lib.optionalAttrs (ignorePatterns != []) {inherit ignorePatterns;};

  commonFolders = [
    {
      suffix = "repos/projects";
      id = "projects";
    }
    {
      suffix = "Documents/Zed";
      id = "zed-journal";
      label = "zed-journal-directory";
    }
    {
      suffix = ".agents/skills";
      id = "zed-skills";
      label = "zed-skills-directory";
      versioning = true;
    }
    {
      suffix = ".config/zed";
      id = "zed-config";
      label = "zed-config-directory";
      versioning = true;
    }
    {
      suffix = ".config/opencode";
      id = "opencode-config";
      label = "opencode-config-directory";
      versioning = true;
      ignorePatterns = ["node_modules"];
    }
  ];

  folders =
    builtins.listToAttrs (map (folder: {
        name = "${home}/${folder.suffix}";
        value = mkSyncthingFolder folder;
      })
      commonFolders)
    # Gate the oMLX models directory since the mac-mini has a tiny drive
    // lib.optionalAttrs config.extras.syncthing.enableOmlxModels {
      "${home}/.omlx/models" = mkSyncthingFolder {
        suffix = ".omlx/models";
        id = "omlx-models";
        devices = config.extras.syncthing.omlxModelsTarget;
      };
      "${home}/.config/hex" = mkSyncthingFolder {
        suffix = ".config/hex";
        id = "hex-config-directory";
        devices = config.extras.syncthing.omlxModelsTarget;
      };
    };
in
  lib.mkIf config.extras.extraPackages.macOnly.enable {
    services.syncthing = {
      enable = true;
      overrideFolders = true;
      overrideDevices = true;
      settings.folders = folders;
    };
  }
