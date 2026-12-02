{
  description = "Ondřej Kučera's infrastructure configuration.";

  inputs = {

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    sops-nix.url = "github:Mic92/sops-nix";

    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix/";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    comin = {
      url = "github:nlewo/comin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    secrets = {
      url = "git+ssh://git@nas:2222/kucendro/secrets.git";
      flake = false;
    };

    nixdiag = {
      url = "github:kucendro/nixdiag";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    scry = {
      url = "github:JirkaKlimes/scry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lazybaka = {
      url = "git+ssh://git@nas:2222/kucendro/lazybaka.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    portfolio = {
      url = "git+ssh://git@nas:2222/kucendro/portfolio.git?lfs=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      sops-nix,
      noctalia,
      home-manager,
      stylix,
      disko,
      nix-darwin,
      nixos-generators,
      deploy-rs,
      secrets,
      nixdiag,
      ...
    }@inputs:
    let
      me = import (inputs.secrets + "/me.nix");

      flakeDir = "os";

      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      nixosHosts = {

        nixbook = {
          profile = "desktop";
          targetModule = ./hosts/nixbook;
          hardwareModule = ./hosts/nixbook/hw-configuration.nix;
          extraModules = [
          ];
        };

        edge = {
          profile = "headless";
          targetModule = ./hosts/edge;
          hardwareModule = ./hosts/edge/hw-configuration.nix;
          extraModules = [
            disko.nixosModules.disko
          ];
        };

        nas = {
          profile = "headless";
          targetModule = ./hosts/nas;
          hardwareModule = ./hosts/nas/hw-configuration.nix;
          extraModules = [
            disko.nixosModules.disko
          ];
        };

        # stockholm = {
        #   profile = "workstation";
        #   targetModule = ./hosts/aws/stockholm.nix;
        # };

      };

      darwinHosts = {

        mac = {
          profile = "darwin";
          targetModule = ./hosts/mac;
        };

      };

      hostNames = builtins.attrNames nixosHosts ++ builtins.attrNames darwinHosts;

      inherit
        (import ./lib/mk-system.nix {
          inherit
            inputs
            me
            flakeDir
            hostNames
            ;
        })
        mkSystem
        mkDarwin
        linuxModules
        specialArgs
        ;

    in

    {
      nixosConfigurations = nixpkgs.lib.mapAttrs mkSystem nixosHosts;

      darwinConfigurations = nixpkgs.lib.mapAttrs mkDarwin darwinHosts;

      deploy = import ./flake/deploy.nix {
        inherit deploy-rs me self;
      };

      packages = nixpkgs.lib.genAttrs systems (
        import ./flake/packages.nix {
          inherit
            nixpkgs
            nixdiag
            self
            me
            hostNames
            ;
        }
      );

      checks = nixpkgs.lib.genAttrs systems (
        system:
        {
          deploy-schema =
            (deploy-rs.lib.${system}.deployChecks (
              self.deploy
              // {
                nodes = nixpkgs.lib.filterAttrs (
                  _: node: node.profiles.system.path.system == system
                ) self.deploy.nodes;
              }
            )).deploy-schema.overrideAttrs
              { preferLocalBuild = true; };
        }
        // import ./flake/checks.nix { inherit nixpkgs self; } system
        // nixpkgs.lib.optionalAttrs (nixpkgs.lib.hasSuffix "-linux" system) (
          import ./tests {
            inherit
              nixpkgs
              nixosHosts
              linuxModules
              specialArgs
              ;
          } system
        )
      );

      ci =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
        in
        pkgs.linkFarm "ci" {
          checks = pkgs.linkFarm "checks" self.checks.x86_64-linux;
          hosts = pkgs.linkFarm "hosts" (
            nixpkgs.lib.mapAttrs (_: host: host.config.system.build.toplevel) self.nixosConfigurations
          );
        };

      apps = nixpkgs.lib.genAttrs systems (
        import ./flake/apps.nix {
          inherit nixpkgs me self;
        }
      );

      devShells = nixpkgs.lib.genAttrs systems (
        import ./flake/devshell.nix {
          inherit nixpkgs;
        }
      );

    };
}
