{ pkgs, ... }:

{
  imports = [
    ./python.nix
    ./R.nix
  ];

  home.packages = with pkgs; [
    # Terminals & Shell
    fish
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
    spotify
    spotube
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
  };

  # Rijan: For emacs

  programs.emacs = {
    enable = true;
    package = pkgs.emacs;
    extraPackages = epkgs: with epkgs; [
        org-roam
    ];
  };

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
