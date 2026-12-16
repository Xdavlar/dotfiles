{...}: {
  # Shares from the Synology NAS that every host mounts. Hosts can add more
  # under fileSystems."/mnt/Synology/<name>" with the same options.
  flake.nixosModules.synology-nfs = let
    share = name: {
      device = "192.168.0.107:/volume1/${name}";
      fsType = "nfs";
      options = ["defaults" "nofail" "nfsvers=4" "x-systemd.automount"];
    };
  in {
    fileSystems = {
      "/mnt/Synology/download" = share "downloads";
      "/mnt/Synology/media" = share "media";
    };
  };
}
