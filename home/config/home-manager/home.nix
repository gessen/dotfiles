{
  pkgs,
  extraPkgs,
  username,
  ...
}:

{
  home = {
    username = username;
    homeDirectory = "/home/${username}";

    packages = with pkgs; [
      ast-grep
      atuin
      bat
      btop
      bun
      capnproto
      cargo-cross
      cmake
      delta
      diffnav
      difftastic
      dtach
      dua
      emacs
      enchant
      enchant.dev
      eza
      fd
      fzf
      git
      git-lfs
      glib.dev
      hunspellDicts.en_US
      jj-starship
      jjui
      jq
      jujutsu
      kitty.terminfo
      less
      librsync
      libsysprof-capture
      libtool
      man-pages
      man-pages-posix
      mergiraf
      meson
      mise
      mold
      ninja
      nodejs
      nuspell
      pandoc
      patchelf
      pcre2.dev
      prettier
      protobuf
      ripgrep
      rsync
      ruff
      sccache
      serie
      shellcheck
      shfmt
      starship
      tombi
      tree
      ty
      typescript
      unzip
      uv
      yazi
      zoxide
      zstd

      extraPkgs.cross-completion
      extraPkgs.dewploy
      extraPkgs.ew-buildenv
      extraPkgs.ew-devenv
      extraPkgs.osc52
    ];

    stateVersion = "25.05";

    extraProfileCommands = ''
      rm -rf "$out/share/mime"
    '';
  };

  programs.home-manager.enable = true;

  programs.man = {
    enable = true;
    generateCaches = true;
  };
}
