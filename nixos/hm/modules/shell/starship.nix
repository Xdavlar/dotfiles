{lib, ...}: {
  # Cross-shell prompt (https://starship.rs).
  # Preset: https://starship.rs/presets/gruvbox-rainbow
  # Based on: starship preset gruvbox-rainbow -o starship-gruvbox-rainbow.toml
  # Local edits (re-apply if regenerating): $hostname segment, clock ($time) removed.
  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    settings = lib.importTOML ./starship-gruvbox-rainbow.toml;
  };
}
