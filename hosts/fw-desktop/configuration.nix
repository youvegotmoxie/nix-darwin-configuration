{
  mainUser,
  pkgs,
  ...
}: let
  keys = import ../shared/conf/ssh-keys.nix;
in {
  imports = [
    ./hardware-configuration.nix
    ../../hosts/shared/configuration.nix
  ];

  boot.kernelParams = [
    "amdgpu.gttsize=126976"
    "amd_iommu=off"
    "ttm.pages_limit=32505856"
  ];

  services.fwupd.enable = true;

  environment.systemPackages = with pkgs; [fwupd];

  # Allow SSH from work, personal laptop, iPhone, and llama-server
  users.users.${mainUser}.openssh.authorizedKeys.keys = [
    keys.workLaptop
    keys.personalLaptop
    keys.iphone
    keys.llamaServer
  ];
}
