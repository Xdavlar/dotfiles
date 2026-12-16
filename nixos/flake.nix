{
  description = "Erik's NixOS configuration";

  # To update any input use: nix flake update <input>
  inputs = {
    claude-code.url = "github:sadjow/claude-code-nix";
    # Follows the system nixpkgs: finna dlopens Mesa's Vulkan/EGL drivers from
    # /run/opengl-driver, which must match finna's glibc or the GUI gets no GPU.
    finna = {
      url = "gitlab:Davlar/finna";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    # File manager. Follows nixpkgs-unstable, same reason as noctalia below.
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nixos-vscode-server.url = "github:nix-community/nixos-vscode-server";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    # Follows nixpkgs-unstable so we don't carry a third nixpkgs (and its whole
    # dependency closure) around. Trade-off: noctalia.cachix.org only has
    # binaries for upstream's own nixpkgs pin, so noctalia usually builds locally.
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # UniFi OS Server (podman) for atlas. Deliberately NOT in auto-upgrade's
    # inputsToUpdate: UniFi upgrades should be manual (nix flake update unifi-os-server).
    unifi-os-server = {
      url = "github:rcambrj/unifi-os-server";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} ({config, ...}: let
      m = config.flake.nixosModules;
      inherit (config.flake.lib) mkHomesFor;

      # Every host: shared modules + hosts/<name>/{configuration,hardware-configuration}.nix
      mkHost = hostName: modules:
        inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules =
            modules
            ++ [
              ./hosts/${hostName}/hardware-configuration.nix
              ./hosts/${hostName}/configuration.nix
              # Important for all the $(hostname) configuration to work
              {networking.hostName = hostName;}
            ];
        };
    in {
      systems = ["x86_64-linux"];

      imports = [(inputs.import-tree ./system)];

      flake.nixosConfigurations = {
        # Desktop
        kratos = mkHost "kratos" [
          m.system-core
          m.localization_swe
          m.synology-nfs
          m.sway
          m.sddm
          m.plasma6
          m.removable-media
          m.languagetool
        ];

        # Home server
        atlas = mkHost "atlas" [
          m.system-core
          m.localization_swe
          m.synology-nfs
          m.auto-upgrade
          inputs.nixos-vscode-server.nixosModules.default
          inputs.unifi-os-server.nixosModules.unifi-os-server
        ];
      };

      flake.homeConfigurations =
        mkHomesFor "kratos" ["erik" "maria"]
        // mkHomesFor "atlas" ["erik"];
    });
}
