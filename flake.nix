{
    description = "GhiffariOS - Personal NixOS Configuration";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

        home-manager = {
            url = "github:nix-community/home-manager/release-26.05";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        niri-dots = {
            url = "path:/home/ghiffari/Workspace/personal/niri-dots";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        dwproton = {
            url = "github:imaviso/dwproton-flake";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # Wayland-native Latte Dock fork; follows our nixpkgs so it builds
        # against the same Plasma 6.6 ABI as the running session.
        latte-dock-ng = {
            url = "github:ruizhi-lab/latte-dock-ng";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        sops-nix = {
            url = "github:Mic92/sops-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        stylix = {
            url = "github:nix-community/stylix/release-26.05";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        # Upstream Recompia flake pins nixos-unstable in its own flake.lock
        # (e.g. .NET 10 harness & npm/cargo deps), so do not override nixpkgs.
        recompia.url = "github:Dittobyte/Recompia";
    };

    outputs = inputs@{ self, nixpkgs, home-manager, ... }:

        let
            mkHost = {
                host,
                home,
                username ? "ghiffari",
                system ? "x86_64-linux",
            }:

                nixpkgs.lib.nixosSystem {
                    inherit system;
                    specialArgs = {
                        inherit inputs;
                    };

                    modules = [
                        host

                        inputs.latte-dock-ng.nixosModules.default
                        inputs.sops-nix.nixosModules.sops
                        inputs.stylix.nixosModules.stylix

                        home-manager.nixosModules.home-manager

                        {
                            home-manager.useGlobalPkgs = true;
                            home-manager.useUserPackages = true;
                            home-manager.backupFileExtension = "backup";
                            home-manager.overwriteBackup = true;

                            home-manager.extraSpecialArgs = {
                                inherit inputs;
                            };

                            home-manager.users.${username} = import home;
                        }
                    ];
                };
        in
        {
            nixosConfigurations = {
                ghiffari-workstation = mkHost {
                    host = ./hosts/ghiffari-workstation;
                    home = ./home/ghiffari;
                };
            };

            devShells.x86_64-linux.reversing = import ./shells/reversing.nix {
                pkgs = nixpkgs.legacyPackages.x86_64-linux;
            };

            formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
        };
}
