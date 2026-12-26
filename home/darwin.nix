{ ... }:

{
  imports = [ ./common.nix ];

  home.homeDirectory = "/Users/ivan";

  home.shellAliases = {
    cat = "bat --style=header,grid";
    ls = "lsd";
    lg = "lazygit";
  };

  programs.git.settings.push.autoSetupRemote = true;

  programs.claude-code.settings.theme = "auto";

  # Homebrew installs the app; Home Manager only manages its profile.
  programs.firefox.package = null;
}
