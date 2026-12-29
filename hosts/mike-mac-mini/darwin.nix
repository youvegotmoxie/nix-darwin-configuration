{mainUser, ...}: let
  keys = import ../shared/conf/ssh-keys.nix;
in {
  imports = [../shared/darwin.nix];

  # Allow SSH from work, personal laptop and iPhone
  users.users.${mainUser}.openssh.authorizedKeys.keys = [
    keys.workLaptop
    keys.personalLaptop
    keys.iphone
  ];

  extras.homebrew = {
    personalOnly.enable = true;
    miniOnly.enable = true;
  };
}
