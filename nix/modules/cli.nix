{ pkgs, ... }:

let
  # btop dlopens libnvidia-ml.so.1 by soname for GPU monitoring, but nothing
  # puts /run/opengl-driver/lib on its search path
  btopPkg = pkgs.btop.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.makeWrapper ];
    postInstall = (old.postInstall or "") + ''
      wrapProgram $out/bin/btop --prefix LD_LIBRARY_PATH : /run/opengl-driver/lib
    '';
  });
in
{
  # Common command-line tools shared by servers, desktops and laptops.
  environment.systemPackages = with pkgs; [
    bat
    btopPkg
    curl
    duf
    eza
    fd
    fzf
    git
    git-lfs
    git-credential-manager
    gnupg
    jq
    lazygit
    ncdu
    ollama
    opencode
    pass
    ripgrep
    rsync
    sd
    stow
    tldr
    tmux
    tree
    unzip
    vim
    wget
    yazi
    yq-go
    zip
    zoxide
  ];

  # Shell configuration for the tools above.
  programs.fzf = {
    keybindings = true;
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -U fish_greeting ""
    '';
    shellAliases = {
      ls = "eza --icons=always";
      ll = "eza -l --icons=always";
      la = "eza -la --icons=always";
      cat = "bat --style=plain";
      top = "btop";
      gss = "git status -s";
      gsu = "git submodule update";
    };
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };
}
