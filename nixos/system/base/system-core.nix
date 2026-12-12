{...}: {
  # Shared by every host.
  flake.nixosModules.system-core = {pkgs, ...}: {
    nixpkgs.config.allowUnfree = true;

    nix.settings = {
      experimental-features = ["nix-command" "flakes"];
      auto-optimise-store = true;
    };
    # Without --delete-older-than, old system generations keep everything alive
    nix.gc = {
      automatic = true;
      dates = "monthly";
      options = "--delete-older-than 30d";
    };

    boot.loader.systemd-boot.enable = true;

    services.tailscale.enable = true;

    environment.systemPackages = with pkgs; [
      alejandra
      bat
      fastfetch
      fd
      fzf
      git
      git-lfs
      htop
      ripgrep
      ripgrep-all
      shellcheck
      tldr
      tmux
      tree
      vim
      wget
    ];
  };
}
