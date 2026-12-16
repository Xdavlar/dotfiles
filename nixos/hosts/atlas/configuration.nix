{...}: {
  boot.loader.systemd-boot.enable = true;

  nixpkgs.config.allowUnfree = true;

  services = {
    sshd.enable = true;
    tailscale.enable = true;
    vscode-server.enable = true;
    cron = {
      enable = true;
      systemCronJobs = [
        "0 0 * * * root docker image prune -a -f"
      ];
    };
  };

  virtualisation.docker = {
    enable = true;
    liveRestore = false;
  };

  # Start Docker only after the NAS shares have been mounted (or failed to). With
  # x-systemd.automount alone, containers trigger the mount at boot, and if the NAS
  # is slow they fail with "no such device" and never retry. Wants (not Requires)
  # so Docker still starts if the NAS is down; only the NAS-backed containers fail.
  systemd.services.docker = let
    nasMounts = ["mnt-Synology-download.mount" "mnt-Synology-media.mount"];
  in {
    wants = nasMounts;
    after = nasMounts;
  };

  # UniFi OS Server runs in rootful podman next to Docker (no dockerCompat, so the
  # docker CLI is untouched). Web UI: https://unifi.nest.tk-crow.se via Traefik in
  # /srv/docker, or https://192.168.0.244:11443 directly. Host port 8080 (device
  # inform) is reserved for it, which is why Traefik no longer publishes 8080.
  virtualisation.podman.enable = true;
  virtualisation.oci-containers.backend = "podman";
  services.unifi-os-server = {
    enable = true;
    uosSystemIP = "192.168.0.244";
    openFirewallUiPort = true;
    openFirewallServicePorts = true;
  };

  localization_swe.enable = true;
  nix.settings.experimental-features = ["nix-command" "flakes"];
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "monthly";
  };

  users.users.erik = {
    isNormalUser = true;
    home = "/home/erik";
    extraGroups = ["wheel" "docker"];
  };

  fileSystems = {
    "/mnt/Synology/download" = {
      device = "192.168.0.107:/volume1/downloads";
      fsType = "nfs";
      options = ["defaults" "nofail" "nfsvers=4" "x-systemd.automount"];
    };
    "/mnt/Synology/media" = {
      device = "192.168.0.107:/volume1/media";
      fsType = "nfs";
      options = ["defaults" "nofail" "nfsvers=4" "x-systemd.automount"];
    };
    "/mnt/Synology/CAD" = {
      device = "192.168.0.107:/volume1/CAD";
      fsType = "nfs";
      options = ["defaults" "nofail" "nfsvers=4" "x-systemd.automount"];
    };
  };

  system.stateVersion = "23.11";
}
