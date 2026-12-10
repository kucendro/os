{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
{
  home.pointerCursor.enable = true;

  home.packages =
    with pkgs;
    [
      glib
      vial
      audacity
      element-desktop
      davinci-resolve
      telegram-desktop
      music-assistant-desktop
      blender
      inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
      wl-clipboard
      wtype
      rofimoji
      fuzzel
      nautilus
      loupe
      spotify
      qdirstat
      gpu-screen-recorder
      moonlight-qt
      gnome-network-displays
      gnome-disk-utility
      gnome-online-accounts-gtk
      gnome-clocks
      gnome-maps
      gnome-system-monitor
      gnome-weather
      gnome-contacts
      gnome-music
      gnome-sound-recorder
      gnome-calendar
      mongodb-compass
      nwg-displays
      adwaita-icon-theme
      gnome-keyring
      grim
      slurp
      anki
      # zotero
      jupyter
    ]
    ++ lib.attrValues (import ../packages/artcraft.nix { inherit pkgs lib; });

  services = {
    udiskie = {
      enable = true;
      settings = {
        program_options = {
          file_manager = "${pkgs.nautilus}/bin/nautilus";
        };
      };
    };
  };

  programs = {
    kitty = {
      enable = true;
      settings = {
        confirm_os_window_close = 0;
        dynamic_background_opacity = true;
        enable_audio_bell = false;
        mouse_hide_wait = "-1.0";
        background_blur = 5;
        transparent_background_colors = config.lib.stylix.colors.withHashtag.base01;
      };
    };
  };
}
