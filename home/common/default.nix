# Home configuration shared by every OS. OS-specific parts live in
# home/<os>/ and are imported next to this module by flake.nix.
{
  config,
  pkgs,
  username,
  ...
}: let
  # lazy.nvim rewrites lazy-lock.json on install/update/clean, which fails on a
  # read-only Nix store file. Link it straight to the repo checkout instead, so
  # those updates show up as a git diff. Assumes the ghq layout below.
  repo = "${config.home.homeDirectory}/workspace/sivchari/dotfiles";
in {
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./ssh.nix
  ];

  home = {
    inherit username;
    stateVersion = "24.11";
    sessionVariables = {
      LIBRARY_PATH = "${pkgs.lib.makeLibraryPath [pkgs.libiconv]}";
    };
  };

  xdg.configFile = {
    "nvim" = {
      source = builtins.path {
        name = "nvim-config";
        path = ../../configs/nvim;
        filter = path: _: baseNameOf path != "lazy-lock.json";
      };
      recursive = true;
    };
    "nvim/lazy-lock.json".source =
      config.lib.file.mkOutOfStoreSymlink "${repo}/configs/nvim/lazy-lock.json";
    "lazygit/config.yml".source = ../../configs/lazygit/config.yml;
    "sheldon/plugins.toml".source = ../../configs/sheldon/plugins.toml;
    "sheldon/zsh/sync.zsh".source = ../../configs/sheldon/zsh/sync.zsh;
    "git/ignore".source = ../../configs/git/ignore;
  };

  programs.home-manager.enable = true;
}
