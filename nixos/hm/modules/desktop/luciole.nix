{
  lib,
  pkgs,
  luciole,
  ...
}: {
  imports = [luciole.homeModules.default];

  # Trash and remote folders need services.gvfs on the system side
  # (enabled by the removable-media module on kratos).
  programs.luciole.enable = true;

  # Default handler for folders. Done imperatively rather than through
  # xdg.mimeApps, since ~/.config/mimeapps.list also holds associations
  # written by apps (firefox, thunderbird, signal, ...) that HM would clobber.
  home.activation.lucioleDefaultFileManager = lib.hm.dag.entryAfter ["writeBoundary"] ''
    run ${pkgs.xdg-utils}/bin/xdg-mime default dev.noctalia.luciole.desktop inode/directory
  '';
}
