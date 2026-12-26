{ pkgs, ... }:

{
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  # The Determinate installer manages Nix itself, including garbage collection.
  nix.enable = false;

  system.primaryUser = "ivan";
  users.users.ivan.home = "/Users/ivan";

  programs.zsh.enable = true;

  environment.systemPackages = with pkgs; [
    android-tools
    bat
    codex
    delta
    fzf
    gh
    lazygit
    lsd
    ripgrep
    tree
  ];

  # GUI apps come from Homebrew, which must already be installed.
  homebrew = {
    enable = true;
    # Uninstalls anything that is not listed here, including its app data.
    onActivation.cleanup = "zap";
    casks = [
      "bambu-studio"
      "firefox"
      "ghostty"
      "libreoffice"
      "linear"
      "openscad@snapshot"
      "proton-mail"
      "raycast"
      "signal"
      "slack"
      "visual-studio-code"
    ];
  };

  system.defaults = {
    dock.autohide = true;
    finder.AppleShowAllFiles = true;
    NSGlobalDomain.KeyRepeat = 2;
  };

  system.stateVersion = 5;
}
