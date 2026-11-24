{ config, pkgs, lib, username, envsetupRoot, ... }:

{
  programs.niri.enable = true;

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      session.default = "niri";
    };
  };

  # Audio stack: PipeWire with PulseAudio compatibility, plus realtime priority.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.printing.enable = true;

  services.teamviewer.enable = true;

  programs.firefox.enable = true;

  # Terminal emulators and the fonts/GUI helpers they need.
  programs.foot = {
    enable = true;
    enableFishIntegration = true;
    theme = "material-design";
    settings = {
      main = {
        term = "xterm-256color";
        font = "CaskaydiaMono Nerd Font:size=12";
      };
      csd = {
        preferred = "none";
      };
      cursor = {
        style = "block";
      };
    };
  };

  system.activationScripts.stow-desktop-configs = ''
    for pkg in niri noctalia; do
      src="${envsetupRoot}/$pkg/$pkg"
      target="/home/${username}/.config/$pkg"
      [ -d "$src" ] || continue

      if [ -L "$target" ]; then
        raw="$(readlink "$target")"
        case "$raw" in
          *"/nix/store/"*)
            if [ "$(realpath -m -- "$target")" = "$(realpath -m -- "$src")" ]; then
              continue
            fi
            ;;
          *)
            continue
            ;;
        esac
      fi

      rm -rf "$target"
      ${pkgs.stow}/bin/stow --target="/home/${username}/.config" --dir="${envsetupRoot}" "$pkg"
    done
  '';

  # GUI applications (browsers, communication, media and graphics tools).
  environment.systemPackages = with pkgs; [
    alacritty
    brave
    cmus
    gimp
    inkscape
    kew
    librewolf
    mpv
    rclone
    reaper
    remmina
    signal-desktop
    steam
    teams-for-linux
    teamviewer
    thunderbird
    ungoogled-chromium
    wl-clipboard
    xwayland-satellite
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.caskaydia-mono
    nerd-fonts.noto
  ];
}
