{pkgs, ...}: {
  home.packages = with pkgs; [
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
    golance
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
    ffmpeg-headless
    gnumake
    vhs
    hugo
    mo-viewer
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
