{
  mainUser,
  pkgs,
  ...
}: let
  keys = import ../shared/conf/ssh-keys.nix;
in {
  imports = [../shared/darwin.nix];

  # Only need uv on the work and personal laptops
  environment.systemPackages = [pkgs.uv];

  extras.homebrew = {
    laptopOnly.enable = true;
    personalOnly.enable = true;
  };

  # Increase GPU memory for oMLX
  extras.gpuMemory = "20480";

  # Allow SSH from work laptop and iPhone
  users.users.${mainUser}.openssh.authorizedKeys.keys = [
    keys.workLaptop
    keys.iphone
  ];
}
