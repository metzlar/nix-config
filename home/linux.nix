{ pkgs, ... }:
let
  terminalProfile = "b1dcc9dd-5262-4d8d-a863-c897e6d979b9";
in
{
  imports = [ ./common.nix ];

  home.homeDirectory = "/home/ivan";

  home.packages = with pkgs; [
    signal-desktop
    protonmail-desktop
    gnome-terminal
    openscad
    bambu-studio
    slack
    libreoffice # Office suite (Writer, Calc, Impress, ...)
    hunspell # Spell checking for LibreOffice
    hunspellDicts.en_CA
  ];

  # Reuse the existing Firefox profile so bookmarks and history are kept.
  programs.firefox.profiles.default.path = "elni79cd.default";

  services.emacs.client = {
    enable = true; # Generates an "Emacs (Client)" .desktop item
    arguments = [ "-c" ]; # Automatically opens a new graphical frame
  };

  xdg.desktopEntries = {
    "proton-mail" = {
      name = "Proton Mail";
      exec = "proton-mail %U";
      icon = "protonmail"; # Or specify a path to a custom icon if the default isn't picked up
      comment = "Proton Mail Desktop Client";
      categories = [
        "Network"
        "Email"
      ];
      mimeType = [ "x-scheme-handler/mailto" ];
      settings = {
        # Optional: Forces X11 mode if the app screen is blank/flickering under Wayland
        # Exec = "proton-mail --ozone-platform=x11 %U";
      };
    };
  };

  # Hardship to get gnome-terminal to use Dracula colors
  dconf.settings = {
    "org/gnome/terminal/legacy/profiles:" = {
      default = terminalProfile;
      list = [ terminalProfile ];
    };

    "org/gnome/terminal/legacy/profiles:/:${terminalProfile}" = {
      visible-name = "Dracula";

      use-theme-colors = false;
      foreground-color = "#F8F8F2";
      background-color = "#282A36";

      palette = [
        "#21222C"
        "#FF5555"
        "#50FA7B"
        "#F1FA8C"
        "#BD93F9"
        "#FF79C6"
        "#8BE9FD"
        "#F8F8F2"
        "#6272A4"
        "#FF6E6E"
        "#69FF94"
        "#FFFFA5"
        "#D6ACFF"
        "#FF92DF"
        "#A4FFFF"
        "#FFFFFF"
      ];
    };
  };
}
