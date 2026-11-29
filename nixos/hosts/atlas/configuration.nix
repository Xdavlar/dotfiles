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
