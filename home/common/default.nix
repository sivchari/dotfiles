# Home configuration shared by every OS. OS-specific parts live in
# home/<os>/ and are imported next to this module by flake.nix.
{
  pkgs,
  username,
  ...
}: {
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
      source = ../../configs/nvim;
      recursive = true;
    };
    "lazygit/config.yml".source = ../../configs/lazygit/config.yml;
    "sheldon/plugins.toml".source = ../../configs/sheldon/plugins.toml;
    "sheldon/zsh/sync.zsh".source = ../../configs/sheldon/zsh/sync.zsh;
    "git/ignore".source = ../../configs/git/ignore;
  };

  programs.home-manager.enable = true;
}
