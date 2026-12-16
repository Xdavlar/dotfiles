{...}: {
  programs.fzf = {
    enable = true;
    defaultCommand = "rg --files --hidden --glob '!.git'";
    fileWidget = {
      command = "rg --files --hidden --glob '!.git'";
      options = [
        "--preview 'bat --color=always --style=numbers --line-range=:500 {}'"
      ];
    };
  };
}
