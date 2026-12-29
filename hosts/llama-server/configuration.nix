{mainUser, ...}: let
  keys = import ../shared/conf/ssh-keys.nix;
in {
  imports = [
    ./hardware-configuration.nix
    ../../hosts/shared/configuration.nix
  ];

  boot.kernelParams = [
    "amd_iommu=off"
  ];

  # Allow SSH from work, personal laptop, iPhone, and fw-desktop
  users.users.${mainUser}.openssh.authorizedKeys.keys = [
    keys.workLaptop
    keys.personalLaptop
    keys.iphone
    keys.fwDesktop
  ];
}
