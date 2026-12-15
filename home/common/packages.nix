{pkgs, ...}: let
  # Tools nixpkgs does not ship, pinned to GitHub release binaries (see dendrite.yaml).
  dendrite = import ../../packages {inherit pkgs;};
in {
  home.packages = with pkgs;
    dendrite
    ++ [
      # Kubernetes
      kubectl
      kubectx
      kustomize
      kind
      kubebuilder
      k9s
      kubernetes-helm

      # Languages & runtimes
      go # bootstrap compiler for source builds
      rustup
      bun
      uv
      protobuf

      # Language servers & formatters
      gopls
      gotools # goimports, run on save by mattn/vim-goimports
      lua-language-server
      typescript-language-server
      stylua

      # CLI tools
      gh
      ghq
      lazygit
      sheldon
      carapace
      difftastic
      fzf
      ripgrep
      jq
      gnumake
      vhs
      hugo
      plan9port

      # Editors & agents
      neovim
      claude-code
      codex

      # Fonts
      nerd-fonts.hack
      go-font
    ];
}
