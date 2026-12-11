{
  nixpkgs,
  nixdiag,
  self,
  me,
  hostNames,
}:

system:

let
  pkgs = nixpkgs.legacyPackages.${system};
  inherit (nixpkgs) lib;

  setups =
    file: prefix:
    lib.mapAttrs' (n: v: lib.nameValuePair "${prefix}-${n}" v) (
      import file {
        inherit lib me;
        hosts = hostNames;
      } pkgs
    );
in
setups ../services/phones/android/termux-setup.nix "termux-setup"
// setups ../services/phones/ios/blink-setup.nix "blink-setup"
// {
  phone-theme = import ../services/phones/theme.nix { inherit me; } pkgs;
  tg = pkgs.writeShellApplication {
    name = "tg";
    meta.description = "Send Telegram message";
    runtimeInputs = [
      pkgs.curl
      pkgs.coreutils
    ];
    text = builtins.readFile ../automations/telegram.sh;
  };
}
// lib.optionalAttrs (system == "x86_64-linux") (
  import ../packages/artcraft.nix { inherit pkgs lib; }
  // {
    workstation = import ../packages/workstation.nix {
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      inherit me lib;
    };
    docs = import ./docs.nix {
      inherit
        nixdiag
        nixpkgs
        self
        me
        hostNames
        ;
    } system;
  }
)
