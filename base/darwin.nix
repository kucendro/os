{
  pkgs,
  me,
  flakeDir,
  ...
}:

{
  imports = [
    ./common.nix
    ../services/monitoring/agent-darwin.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  system = {
    primaryUser = me.name;
    stateVersion = 6;
  };

  users.users.${me.name} = {
    home = "/Users/${me.name}";
    shell = pkgs.zsh;
  };

  nix = {
    enable = true;
    optimise.automatic = true;
  };

  programs = {
    zsh.enable = true;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = false;
    };
  };

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      cleanup = "uninstall";
      extraFlags = [ "--force" ];
    };
    casks = [
      "ghostty"
      "raycast"
    ];
  };

  services.tailscale.enable = true;

  sops = {
    age = {
      keyFile = "/Users/${me.name}/.config/sops/age/keys.txt";
      sshKeyPaths = [ ];
    };

    gnupg.sshKeyPaths = [ ];
  };

  environment = {
    variables.NH_FLAKE = "/Users/${me.name}/${flakeDir}";
    systemPath = [ "/opt/homebrew/bin" ];
    systemPackages = [ pkgs.nh ];
  };

}
