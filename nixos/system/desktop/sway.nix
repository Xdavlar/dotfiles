{...}: {
  flake.nixosModules.sway = {pkgs, ...}: {
    services.xserver.enable = true;

    programs.sway = {
      enable = true;
      wrapperFeatures.gtk = true;
    };

    xdg.portal = {
      enable = true;
      wlr.enable = true;
      extraPortals = [pkgs.xdg-desktop-portal-gtk];
    };
  };
}
