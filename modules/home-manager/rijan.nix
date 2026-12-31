{ pkgs, config, lib, ... }:

let
  emacsStableDir = "${config.home.homeDirectory}/.config/emacs-stable";
  emacsExperimentalDir = "${config.home.homeDirectory}/.config/emacs-exp";

  # Both launchers use the exact same Emacs derivation.  Only the user
  # directory (and therefore init.el, early-init.el, ELPA, caches, etc.)
  # differs between the two profiles.
  mkEmacsProfile = name: dir:
    pkgs.writeShellApplication {
      inherit name;
      text = ''
        exec ${config.programs.emacs.finalPackage}/bin/emacs \
          --init-directory=${lib.escapeShellArg dir} "$@"
      '';
    };

  emptyEmacsInit = pkgs.writeText "emacs-profile-init.el" ''
    ;;; init.el --- Profile-specific Emacs configuration -*- lexical-binding: t; -*-
  '';

  # Seed files set a distinct X11 resource class, which becomes WM_CLASS's
  # class.  GNOME Shell uses this to keep the two profiles' windows/icons
  # separate, even though both run the same Emacs binary.
  emacsStableEarlyInit = pkgs.writeText "emacs-stable-early-init.el" ''
    ;;; early-init.el --- Stable profile early init -*- lexical-binding: t; -*-
    (setq x-resource-class "EmacsStable")
  '';

  emacsExperimentalEarlyInit = pkgs.writeText "emacs-exp-early-init.el" ''
    ;;; early-init.el --- Experimental profile early init -*- lexical-binding: t; -*-
    (setq x-resource-class "EmacsExp")
  '';

  emacsMimeTypes = [
    "text/english"
    "text/plain"
    "text/x-makefile"
    "text/x-c++hdr"
    "text/x-c++src"
    "text/x-chdr"
    "text/x-csrc"
    "text/x-java"
    "text/x-moc"
    "text/x-pascal"
    "text/x-tcl"
    "text/x-tex"
    "application/x-shellscript"
    "text/x-c"
    "text/x-c++"
  ];
in

{
  imports = [
    ./python.nix
    ./R.nix
  ];

  home.packages = with pkgs; [
    # Terminals & Shell
    fish
    oils-for-unix
    ghostty
    tmux
    zellij
    jujutsu
    atuin
    fzf
    ripgrep
    tree
    yazi
    lazygit
    jq
    gh
    difftastic

    # Editors
    helix
    codex
    neovim
    mousepad
    pi-coding-agent
    zed-editor
    goose-cli
    goose-desktop

    # Emacs profiles (both use the same programs.emacs.finalPackage)
    # GUI: emacs-stable / emacs-exp; TUI: add -nw.
    (mkEmacsProfile "emacs-stable" emacsStableDir)
    (mkEmacsProfile "emacs-exp" emacsExperimentalDir)

    # Browsers
    brave
    firefox
    ladybird
    vivaldi
    chromium
    tor-browser
    geary

    # Communication
    beeper
    ripcord
    thunderbird
    zoom-us

    # Media
    audacity
    clementine
    gimp
    inkscape
    foliate
    jellyfin-ffmpeg
    kdePackages.kdenlive
    monophony
    obs-studio
    sox
    vlc
    yt-dlp
    ytdownloader

    # Documents
    calibre
    joplin-desktop
    libreoffice
    logseq
    pandoc
    sioyek
    tesseract
    typst
    tinymist
    zotero
    languagetool # For grammar checking
    vale # For style checking
    keepassxc

    # Development — Version Control
    git
    mercurial

    # Development — Build Tools
    autoconf
    automake
    gnumake

    # Development — Languages
    cargo
    rustc
    racket
    gccgo13
    nim
    xonsh
    asciidoctor-with-extensions
    nimble
    nimlangserver
    julia
    flutter
    zig
    sbcl
    perl
    c2nim
    uv
    pixi
    roc
    quarto

    # Development — Debugging
    gdb
    valgrind

    # Development — LSP
    pyright

    # Databases
    duckdb
    postgresql_16
    sqlite-interactive
    csvlens

    # Bioinformatics
    bcftools
    htslib
    plink-ng
    vcftools

    # Cloud & Networking
    awscli2
    backblaze-b2
    inetutils
    mosh
    wrangler
    repomix
    openconnect
    proton-vpn
    rclone
    slackdump
    wget
    ipset
    blocky

    # Desktop
    anki-bin
    authenticator
    gnomeExtensions.auto-move-windows
    gnomeExtensions.caffeine
    gnomeExtensions.copyous
    gnomeExtensions.run-or-raise
    gnomeExtensions.stopwatch
    gnome-podcasts
    onedriver
    syncthing
    waydroid
    xournalpp

    # Utilities
    bzip2
    comma
    hugo
    mermaid-cli
    imagemagick
    # ncurses  # Conflicts with ghostty's terminfo
    notcurses
    ollama
    stow
    the-way
    poppler
    unzip
    xclip
    xz
    zip

    # System Libraries
    glibc
    jdk17
    libgcc
    samba
    zlib
    zlib.dev
    mkdocs

    # Misc
    filen-cli
    filen-desktop

    # Printers
    canon-cups-ufr2

    # Fonts
    nerd-fonts.tinos
    atkinson-hyperlegible-mono

    nix-update
    affine
    antigravity-ide-fhs
    vscodium-fhs
    sshfs

    #window manager
    sway
  ];



  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    enableNushellIntegration = true;
  };

  programs.nushell = {
    enable = true;
  };

  programs.alacritty = {
    enable = true;

    settings = {
      # Start Nushell in Alacritty without changing the login shell.
      terminal.shell.program = "${pkgs.nushell}/bin/nu";
    };
  };

  programs.wezterm = {
    enable = true;

    settings = {
      # Override the login shell only for WezTerm. Other terminals keep fish.
      default_prog = [ "${pkgs.oils-for-unix}/bin/ysh" ];
    };
  };

  # Rijan: For emacs

  programs.emacs = {
    enable = true;
    package = pkgs.emacs;
    extraPackages = epkgs: with epkgs; [
      org
      org-roam
    ];
  };

  # Reuse the standard emacs.desktop ID for the stable profile so existing
  # GNOME favorites and MIME associations keep working.  The experimental
  # profile gets its own launcher and icon.
  xdg.desktopEntries = {
    emacs = {
      name = "Emacs (Stable)";
      genericName = "Text Editor";
      comment = "Edit text with the stable Emacs profile";
      exec = "emacs-stable %F";
      icon = "emacs";
      terminal = false;
      categories = [ "Development" "TextEditor" ];
      mimeType = emacsMimeTypes;
      startupNotify = true;
      settings = {
        StartupWMClass = "EmacsStable";
        Keywords = "emacs;stable;text;editor;";
      };
    };

    emacs-exp = {
      name = "Emacs (Experimental)";
      genericName = "Text Editor";
      comment = "Edit text with the experimental Emacs profile";
      exec = "emacs-exp %F";
      # Artwork intentionally lives outside the repo/Nix store.
      icon = "${config.home.homeDirectory}/.local/share/icons/emacs-exp.png";
      terminal = false;
      categories = [ "Development" "TextEditor" ];
      mimeType = emacsMimeTypes;
      startupNotify = true;
      settings = {
        StartupWMClass = "EmacsExp";
        Keywords = "emacs;experimental;text;editor;";
      };
    };

    # Keep emacsclient functional for MIME/org-protocol handlers without
    # showing a third Emacs launcher in the application grid.
    emacsclient = {
      name = "Emacs (Client)";
      genericName = "Text Editor";
      comment = "Edit text with an Emacs client";
      exec = "${config.programs.emacs.finalPackage}/bin/emacsclient --alternate-editor= --create-frame %F";
      icon = "emacs";
      terminal = false;
      categories = [ "Development" "TextEditor" ];
      mimeType = emacsMimeTypes ++ [ "x-scheme-handler/org-protocol" ];
      noDisplay = true;
      settings = {
        StartupWMClass = "Emacs";
        Keywords = "emacsclient;";
      };
    };
  };

  # A top-level ~/.emacs takes precedence over the init.el selected by
  # --init-directory.  Seed the stable profile from the existing config and
  # move that legacy file aside once so both profile launchers are isolated.
  # The profile files themselves are intentionally left writable afterwards.
  home.activation.setupEmacsProfiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    stable_dir=${lib.escapeShellArg emacsStableDir}
    experimental_dir=${lib.escapeShellArg emacsExperimentalDir}
    default_dir="${config.home.homeDirectory}/.config/emacs"
    marker="$stable_dir/.profiles-initialized"
    legacy_init="${config.home.homeDirectory}/.emacs"

    if [ ! -e "$marker" ]; then
      run mkdir -p "$stable_dir" "$experimental_dir"

      # Keep plain `emacs` pointing at the stable profile when there is no
      # existing XDG configuration to preserve.
      if [ ! -e "$default_dir" ] && [ ! -L "$default_dir" ]; then
        run ln -s "$stable_dir" "$default_dir"
      fi

      if [ ! -e "$stable_dir/init.el" ] && [ ! -L "$stable_dir/init.el" ]; then
        if [ -f "$legacy_init" ] || [ -L "$legacy_init" ]; then
          run cp -L "$legacy_init" "$stable_dir/init.el"
        else
          run cp ${emptyEmacsInit} "$stable_dir/init.el"
        fi
      fi

      if [ -f "$legacy_init" ] || [ -L "$legacy_init" ]; then
        backup="${config.home.homeDirectory}/.emacs.before-profiles.$(date +%Y%m%d-%H%M%S)"
        run mv "$legacy_init" "$backup"
        echo "Moved legacy ~/.emacs to $backup"
      fi

      if [ ! -e "$experimental_dir/init.el" ] && [ ! -L "$experimental_dir/init.el" ]; then
        run cp -L "$stable_dir/init.el" "$experimental_dir/init.el"
      fi

      run touch "$marker"
    fi

    # These are seeded independently of the init.el migration marker so
    # existing profiles also gain distinct WM_CLASS values on next rebuild.
    if [ ! -e "$stable_dir/early-init.el" ] && [ ! -L "$stable_dir/early-init.el" ]; then
      run cp ${emacsStableEarlyInit} "$stable_dir/early-init.el"
    fi
    if [ ! -e "$experimental_dir/early-init.el" ] && [ ! -L "$experimental_dir/early-init.el" ]; then
      run cp ${emacsExperimentalEarlyInit} "$experimental_dir/early-init.el"
    fi

    if [ -e "$marker" ] && { [ -f "$legacy_init" ] || [ -L "$legacy_init" ]; }; then
      echo "warning: ~/.emacs exists and overrides the Emacs profile init files" >&2
    fi
  '';

    systemd.user.paths.koofr-sanduk-sync = {
    Unit = {
      Description = "Watch /home/rijan/Sanduk for local changes";
    };
    Path = {
      PathChanged = "/home/rijan/Sanduk";
      TriggerLimitIntervalSec = "10s";
      TriggerLimitBurst = 3;
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  # Also poll Koofr periodically so edits made on Android are pulled down automatically
  systemd.user.timers.koofr-sanduk-sync = {
    Unit = {
      Description = "Periodically bisync /home/rijan/Sanduk with Koofr";
    };
    Timer = {
      OnBootSec = "1m";
      OnUnitActiveSec = "5m";
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  systemd.user.services.koofr-sanduk-sync = {
    Unit = {
      Description = "Bidirectional sync between /home/rijan/Sanduk and Koofr";
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.rclone}/bin/rclone bisync /home/rijan/Sanduk koofr:Sanduk --conflict-resolve newer --conflict-loser num --resilient --recover --exclude '*.lock' --exclude '*.tmp*'";
    };
  };


  fonts.fontconfig.enable = true;


  # Do NOT change after initial setup
  home.stateVersion = "25.05";
}
