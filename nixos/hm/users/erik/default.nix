{pkgs, ...}: {
  imports = [
    ../../modules/shell/bash.nix
    ../../modules/shell/fzf.nix
    ../../modules/shell/git.nix
    ../../modules/shell/zoxide.nix
    ../../modules/shell/starship.nix
    ../../modules/programs/vim.nix
    ../../modules/programs/nano.nix
  ];

  home.username = "erik";
  home.homeDirectory = "/home/erik";

  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  programs.home-manager.enable = true;
}
