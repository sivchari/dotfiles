{pkgs, ...}: {
  programs.zsh = {
    enable = true;
    # sheldon runs compinit deferred (configs/sheldon/plugins.toml); running it
    # here as well walks $fpath twice.
    completionInit = "";
    initContent = ''
      export PATH="''${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

      # plugins.toml is a symlink into the Nix store, whose files are all dated
      # 1970, so mtime never says it changed. Key the cache on the store path.
      cache_dir=''${XDG_CACHE_HOME:-$HOME/.cache}
      sheldon_cache="$cache_dir/sheldon.zsh"
      sheldon_stamp="$cache_dir/sheldon.stamp"
      sheldon_key="''${HOME}/.config/sheldon/plugins.toml"
      sheldon_key="''${sheldon_key:A}"
      if [[ ! -r "$sheldon_cache" || "$(<$sheldon_stamp 2>/dev/null)" != "$sheldon_key" ]]; then
        mkdir -p $cache_dir
        sheldon source > $sheldon_cache && print -r -- "$sheldon_key" > $sheldon_stamp
      fi
      source "$sheldon_cache"
      unset cache_dir sheldon_cache sheldon_stamp sheldon_key

      # Prefer the flake's golance over any copy installed in GOBIN.
      export PATH="${pkgs.golance}/bin:$PATH"
    '';
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    package = pkgs.direnv.overrideAttrs (old: {
      env =
        (old.env or {})
        // {
          CGO_ENABLED = 1;
        };
    });
  };
}
