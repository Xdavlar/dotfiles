{lib, ...}: {
  # Cross-shell prompt (https://starship.rs).
  # Preset: https://starship.rs/presets/gruvbox-rainbow
  # Regenerate with: starship preset gruvbox-rainbow -o starship-gruvbox-rainbow.toml
  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    settings = lib.importTOML ./starship-gruvbox-rainbow.toml;
  };
}
