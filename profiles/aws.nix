{
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  imports = [
    "${modulesPath}/virtualisation/amazon-image.nix"
  ];

  ec2.efi = true;

  boot = {
    kernelPackages = lib.mkForce pkgs.linuxPackages_6_12;

    loader = {
      systemd-boot.enable = lib.mkForce false;
      efi.canTouchEfiVariables = lib.mkForce false;
      timeout = lib.mkForce 1;
    };
  };

  services = {
    openssh.settings.PermitRootLogin = lib.mkForce "no";

    fwupd.enable = lib.mkForce false;
    udisks2.enable = lib.mkForce false;
  };

  stylix.targets.grub.enable = lib.mkForce false;
}
