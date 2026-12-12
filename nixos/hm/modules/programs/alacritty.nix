{...}: {
  # Translated from linux/alacritty.toml, which dotfiles_symlink.sh still uses
  # on non-NixOS machines. Keep the two in step.
  programs.alacritty = {
    enable = true;
    settings = {
      font.size = 12.0;

      # Tokyo Night, from https://github.com/zatchheems/tokyo-night-alacritty-theme
      colors = {
        primary = {
          background = "#1a1b26";
          foreground = "#a9b1d6";
        };
        normal = {
          black = "#32344a";
          red = "#f7768e";
          green = "#9ece6a";
          yellow = "#e0af68";
          blue = "#7aa2f7";
          magenta = "#ad8ee6";
          cyan = "#449dab";
          white = "#787c99";
        };
        bright = {
          black = "#444b6a";
          red = "#ff7a93";
          green = "#b9f27c";
          yellow = "#ff9e64";
          blue = "#7da6ff";
          magenta = "#bb9af7";
          cyan = "#0db9d7";
          white = "#acb0d0";
        };
      };

      keyboard.bindings = [
        {
          key = "Return";
          mods = "Shift";
          # ESC + CR; Nix strings have no \u escape, so go through JSON
          chars = builtins.fromJSON ''"\u001b\r"'';
        }
      ];
    };
  };
}
