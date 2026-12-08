{
  pkgs,
  pkgs-unstable,
  claude-code,
  ...
}: {
  imports = [
    ./default.nix
    ../../modules/programs/alacritty.nix
    ../../modules/programs/neovim.nix
    ../../modules/programs/vscode.nix
    ../../modules/desktop/luciole.nix
    ../../modules/desktop/noctalia.nix
    ../../modules/desktop/sway.nix
    ../../modules/programs/firefox.nix
    ../../modules/programs/finna.nix
    ../../modules/programs/gameshell.nix
  ];

  home.stateVersion = "25.11";

  home.packages = with pkgs; [
    # OS
    dbus
    localsend
    wmctrl

    # Programs
    devenv
    docker-compose
    flameshot
    headsetcontrol
    jellyfin-desktop
    libreoffice
    pandoc
    pinta
    pwvucontrol
    python314
    qemu_kvm
    qview
    snapshot
    texliveSmall
    thunderbird
    unzip
    vlc
    zathura
    zellij

    # Dev
    fd
    gcc
    lazygit
    tree-sitter

    claude-code

    # Unstable
    pkgs-unstable.cura-appimage
    pkgs-unstable.bitwarden-desktop
    pkgs-unstable.discord
    pkgs-unstable.drawio
    pkgs-unstable.google-chrome
    pkgs-unstable.obsidian
    pkgs-unstable.signal-desktop
    pkgs-unstable.spotify
    (pkgs-unstable.aerion.override { withOAuth = true; })
    pkgs-unstable.gitcomet
    pkgs-unstable.winboat

    # Libraries
    libnotify
  ];

  # Auto-mounts SD cards / USB sticks in sway and i3 sessions (plasma has its
  # own device notifier). Needs services.udisks2 on the system side.
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never"; # no systray in the sway config
  };

  xdg.configFile."mako/config".text = ''
    [app-name=flameshot summary="Flameshot Info"]
    invisible=1
  '';

  xdg.configFile."flameshot/flameshot.ini".text = ''
    [General]
    disabledGrimWarning=true
    showStartupLaunchMessage=false
  '';

  programs.bash.shellAliases = {
    lock = "noctalia msg session lock";
    pdf = "zathura";
  };
}
