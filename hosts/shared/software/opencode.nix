{config, ...}: {
  config = {
    launchd.agents.opencode-service = {
      # Start OpenCode at login for machines running Hex
      enable = config.extras.homebrew.laptopOnly.enable;
      domain = "user";
      config = {
        ProgramArguments = [
          "/bin/sh"
          "-c"
          "opencode service start"
        ];
        RunAtLoad = true;
        # Interactive jobs are critical to maintaining a responsive user experience
        ProcessType = "Interactive";
      };
    };
  };
}
