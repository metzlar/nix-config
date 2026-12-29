{ pkgs, pkgs-unstable, ... }:
let
  dracula-zsh = pkgs.fetchFromGitHub {
    owner = "dracula";
    repo = "zsh";
    rev = "master";
    hash = "sha256-unPUH3D89gH0j8/kv1Dl+ybR5n8UX0hJ+SuETtgpJOo=";
  };
in
{
  home.username = "ivan";
  home.stateVersion = "26.05";

  home.sessionVariables = {
    DIRENV_LOG_FORMAT = "";
  };

  home.packages = with pkgs; [
    git
    htop
    nixd # Language server for auto-completion and diagnostics
    nixfmt # Formatter for .nix files
    devenv
    awscli2
    jq # Used by the Claude Code status line script
    pkgs-unstable.pi-coding-agent # Provides the `pi` command
  ];

  home.shellAliases = {
    emacs = "emacs -nw"; # Opens Emacs in terminal mode by default
    ec = "emacsclient -t"; # Opens an Emacs client terminal frame
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # Loaded before .zshrc and Oh My Zsh.
    envExtra = ''
      export ZSH_TMUX_AUTOSTART=true
      export ZSH_TMUX_AUTOCONNECT=true
    '';

    oh-my-zsh = {
      enable = true;
      custom = "${dracula-zsh}";
      theme = "dracula";
      plugins = [
        "git"
        "sudo"
        "tmux"
      ];
    };
  };

  programs.tmux = {
    enable = true;
    clock24 = true;
    extraConfig = ''
      set -g default-shell "${pkgs.zsh}/bin/zsh"
    '';
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        email = "ivan@metzlar.ca";
        name = "metzlar";
      };
      alias = {
        co = "checkout";
        ci = "commit";
        st = "status";
        br = "branch";
        unstage = "reset HEAD --";
        last = "log -1 HEAD";
      };
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    silent = true;
  };

  programs.claude-code = {
    enable = true;
    # The stable channel lags behind on claude-code releases; use unstable so
    # new models are available sooner.
    package = pkgs-unstable.claude-code;
    settings = {
      # model = "claude-5-5-sonnet-20241022";
      # theme = "dark";
      includeCoAuthoredBy = false;
      statusLine = {
        type = "command";
        command = "~/Clones/github.com/metzlar/ai-harness/claude/statusline.sh";
      };
      permissions = {
        defaultMode = "acceptEdits";
        # deny = [ "secrets" ];
      };
    };
    # Manage global context written to ~/.claude/CLAUDE.md
    context = ''
      # For each session
      Read ~/Clones/github.com/metzlar/ai-harness for general instructions.
    '';
  };

  programs.opencode = {
    enable = true;
    # Like claude-code, opencode moves faster than the stable channel.
    package = pkgs-unstable.opencode;
    # Written to ~/.config/opencode/opencode.json. The claude-agent provider
    # runs the local Claude Code CLI, so it bills the Claude subscription
    # that `claude auth login` signed in to. Connect it once with
    # `opencode auth login claude-agent`.
    settings = {
      model = "claude-agent/sonnet";
      small_model = "claude-agent/haiku";
      # opencode downloads npm plugins into ~/.cache/opencode on start.
      plugins = [ "opencode-model-router" ];
    };
    # Manage global rules written to ~/.config/opencode/AGENTS.md
    context = ''
      # For each session
      Read ~/Clones/github.com/metzlar/ai-harness for general instructions.
    '';
  };

  # opencode-model-router delegates work to @fast/@medium/@heavy subagents.
  # Point its default "anthropic" preset at the Claude subscription models
  # instead of the pay-per-token anthropic API provider.
  xdg.configFile."opencode/opencode-model-router.overrides.jsonc".text = builtins.toJSON {
    activePreset = "anthropic";
    presets.anthropic = {
      fast.model = "claude-agent/haiku";
      medium.model = "claude-agent/sonnet";
      heavy.model = "claude-agent/opus";
    };
  };

  # Pi auto-discovers this extension and registers the router/auto model.
  home.file.".pi/agent/extensions/auto-router.ts".source = ./pi/auto-router.ts;

  # Global instructions for Pi.
  home.file.".pi/agent/AGENTS.md".text = ''
    # For each session
    Read ~/Clones/github.com/metzlar/ai-harness for general instructions.
  '';

  programs.firefox = {
    enable = true;
    profiles = {
      default = {
        settings = {
          # Reduces the maximum number of concurrent content processes
          "dom.ipc.processCount" = 4;
          # If you want to aggressively group tabs (disables some site isolation protections)
          "fission.autostart" = false;
        };
      };
    };
  };

  programs.emacs = {
    enable = true;
    package = pkgs.emacs; # or pkgs.emacs-gtk / pkgs.emacs-pgtk
    extraPackages =
      epkgs: with epkgs; [
        nix-mode # Major mode for .nix files
        eglot # Built-in or MELPA LSP client
        corfu # Completion UI (optional, or use company)
        company # Alternative completion framework
        dracula-theme
      ];
    extraConfig = ''
      ;; Enable desktop-save-mode to preserve open files across sessions
      (require 'desktop)
      ;; Set the directory where the .emacs.desktop file will be saved
      (let ((desktop-directory                                                                                                                                             
           (expand-file-name "desktop/" user-emacs-directory)))                                                                                                          
      (make-directory desktop-directory t)                                                                                                                               
      (setq desktop-path (list desktop-directory)                                                                                                                        
            desktop-dirname desktop-directory                                                                                                                            
            desktop-save t                                                                                                                                               
            desktop-load-locked-desktop nil)                                                                                                                             
      (desktop-save-mode 1))

      ;; Load dracula-theme
      (load-theme 'dracula t)

      ;; Enable nix-mode for .nix files
      (use-package nix-mode
        :mode "\\.nix\\'"
        :hook (nix-mode . eglot-ensure))

      ;; Configure eglot to use nixd
      (with-eval-after-load 'eglot
        (add-to-list 'eglot-server-programs
                     '(nix-mode . ("nixd"))))

      ;; Format before save using nixfmt
      (add-hook 'nix-mode-hook
                (lambda ()
                  (add-hook 'before-save-hook #'eglot-format nil t)))
    '';
  };

  services.emacs = {
    enable = true;
    defaultEditor = true; # Sets EDITOR=emacsclient in your user environment
  };
}
