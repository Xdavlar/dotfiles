{...}: {
  flake.nixosModules.sddm = {
    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
    };

    services.displayManager.defaultSession = "sway";
  };
}
