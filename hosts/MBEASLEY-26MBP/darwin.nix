{
  mainUser,
  pkgs,
  ...
}: let
  keys = import ../shared/conf/ssh-keys.nix;
in {
  imports = [../shared/darwin.nix];

  # Increase GPU memory for oMLX
  extras.gpuMemory = "45056";

  # Allow SSH from personal laptop
  users.users.${mainUser}.openssh.authorizedKeys.keys = [
    keys.personalLaptop
    keys.iphone
  ];

  # Only need uv on the work and personal laptops
  environment.systemPackages = [pkgs.uv];

  extras.homebrew = {
    laptopOnly.enable = true;
    workOnly.enable = true;
  };
}
