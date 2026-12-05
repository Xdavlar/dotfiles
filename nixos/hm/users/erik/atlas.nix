{
  pkgs,
  pkgs-unstable,
  ...
}: {
  imports = [
    ./default.nix
    ../../modules/programs/neovim.nix
  ];

  home.stateVersion = "23.11";

  home.packages = with pkgs; [
    atuin
    docker-compose
    libnotify
    mako
    pkgs-unstable.claude-code
    zellij
  ];
}
