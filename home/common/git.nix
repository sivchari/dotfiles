{pkgs, ...}: let
  # Hand git the gh login on demand instead of writing a token into the
  # config. LayerXcom repos are fetched over HTTPS with this.
  ghCredential = {
    helper = [
      ""
      "!${pkgs.gh}/bin/gh auth git-credential"
    ];
  };
in {
  programs.git = {
    enable = true;

    signing = {
      format = "ssh";
      key = "~/.ssh/id_rsa.pub";
      signByDefault = true;
    };

    settings = {
      # git applies the longest matching insteadOf once, so the LayerXcom
      # prefixes (including https itself) win over the general https -> ssh rule.
      url = {
        "git@github.com:".insteadOf = "https://github.com/";
        "https://github.com/LayerXcom/".insteadOf = [
          "https://github.com/LayerXcom/"
          "git@github.com:LayerXcom/"
          "ssh://git@github.com/LayerXcom/"
        ];
      };
      credential = {
        "https://github.com" = ghCredential;
        "https://gist.github.com" = ghCredential;
      };
      http.cookiefile = "~/.gitcookies";
      user = {
        name = "sivchari";
        email = "takuma.shibuya@sivchari.dev";
      };
      alias = {
        a = "add";
        br = "branch";
        cm = "commit -s";
        cma = "commit --amend -s";
        olog = "log --oneline";
        ph = "push origin HEAD";
        phf = "push --force-with-lease origin HEAD";
        plh = "pull origin HEAD";
        rb = "rebase";
        st = "status";
        sts = "stash";
        stsp = "stash pop";
        swc = "switch -c";
        sw = "switch";
      };
      init.defaultBranch = "main";
      core = {
        editor = "nvim";
        ignorecase = false;
        excludesfile = "~/.config/git/ignore";
      };
      diff = {
        colorMoved = "default";
        external = "difft";
      };
      ghq.root = "~/workspace";
    };
  };
}
