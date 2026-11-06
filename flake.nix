{
  description = "My flake thingy";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    hyprland.url = "github:hyprwm/Hyprland";
    catppuccin.url = "github:catppuccin/nix";

    zen-browser.url = "github:0xc000022070/zen-browser-flake/a8f9b6d014c9cfe0615dccb2bc7808713f6e62c2";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";

    hytale-launcher.url = "github:TNAZEP/HytaleLauncherFlake";

    hypredge = {
      url = "github:CyrenArkade/hypredge";
      # url = "git+file:///home/cyren/dev/cpp/hypredge";
      inputs.hyprland.follows = "hyprland";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
    };

		nixpkgs-old.url = "github:NixOS/nixpkgs/b2a8dd2e5543c2dab0a8f20742eb93ebf94a2759";
  };

  outputs = inputs@{ self, nixpkgs, home-manager, zen-browser, hytale-launcher, nixvim, nixpkgs-old, ... }:
    let
      inherit (self) outputs;
      lib = nixpkgs.lib;
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

			oldPkgs = import nixpkgs-old {
				inherit system;
				config.allowUnfree = true;
			};
    in {

		overlays.local = import ./packages;

    packages.${system}.zen-with-sine = import ./home/zen/zen-with-sine.nix {
      inherit pkgs zen-browser inputs;
    };

    nixosConfigurations = {
      nixos = lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs outputs oldPkgs; };
        modules = [ ./configuration.nix ];
      };
    };
    homeConfigurations = {
      alysara = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs outputs oldPkgs; };
        modules = [ 
          ./home/home.nix
          nixvim.homeModules.nixvim
        ];
      };
    };
  };
}
