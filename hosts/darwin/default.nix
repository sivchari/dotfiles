{
  pkgs,
  username,
  ...
}: let
  home = "/Users/${username}";
  basePath = "/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:/usr/bin:/bin:/usr/sbin:/sbin";
  profilePath = "/etc/profiles/per-user/${username}/bin";
  # nix-darwin's services.{sketchybar,jankyborders,aerospace} cannot express the
  # env vars, WorkingDirectory, and external configs we need, so keep hand-written launchd agents
  agentPath = "${profilePath}:${home}/.local/bin:${basePath}";
  bordersPath = "${profilePath}:${basePath}";
in {
  nix.enable = true;
  # pkgs.nix (default) still lags at 2.34.x; track the newest release line
  nix.package = pkgs.nixVersions.latest;
  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    trusted-users = ["root" username];
  };
  # Weekly, Sunday 03:00: drop generations older than 30 days and the store
  # paths only they used, then hard-link identical files.
  nix.gc = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 0;
    };
    options = "--delete-older-than 30d";
  };
  nix.optimise = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 4;
      Minute = 0;
    };
  };

  system.stateVersion = 6;

  # compinit runs once, deferred, from sheldon (configs/sheldon/plugins.toml).
  programs.zsh.enableCompletion = false;
  programs.zsh.enableBashCompletion = false;
  security.pam.services.sudo_local.touchIdAuth = true;

  # eMudhra CA compromise (2026-10): a CA bundle cannot block individual
  # intermediates, so remove the roots the compromised intermediates chain to.
  # Drop each entry once nixpkgs cacert removes it, otherwise the build fails with
  # "Certs in blocklist but not in cert store" (emSign ECC Root CA - G3 went in NSS 3.131.1).
  # https://emudhra.we-have-a-problem.com/
  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
  ];

  system.primaryUser = username;
  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
  };

  launchd.user.agents.sketchybar = {
    serviceConfig = {
      ProgramArguments = ["${pkgs.sketchybar}/bin/sketchybar" "--config" "/Users/${username}/.config/sketchybar/sketchybarrc"];
      WorkingDirectory = "/Users/${username}/.config/sketchybar";
      EnvironmentVariables = {
        CONFIG_DIR = "/Users/${username}/.config/sketchybar";
        HOME = "/Users/${username}";
        USER = username;
        PATH = agentPath;
      };
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  launchd.user.agents.borders = {
    serviceConfig = {
      ProgramArguments = ["/bin/bash" "/Users/${username}/.config/borders/bordersrc"];
      EnvironmentVariables = {
        PATH = bordersPath;
      };
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  launchd.user.agents.aerospace = {
    serviceConfig = {
      ProgramArguments = ["${pkgs.aerospace}/Applications/AeroSpace.app/Contents/MacOS/AeroSpace"];
      EnvironmentVariables = {
        HOME = "/Users/${username}";
        USER = username;
        PATH = agentPath;
      };
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  system.activationScripts.extraActivation.text = ''
    if ! xcode-select -p &>/dev/null; then
      xcode-select --install || true
    fi

    # Grant TCC Bluetooth permission to nix-managed binaries
    # Nix store paths change on every rebuild, so we re-grant on each activation.
    TCC_DB="/Users/${username}/Library/Application Support/com.apple.TCC/TCC.db"
    for bin in ${pkgs.blueutil}/bin/blueutil ${pkgs.btmon}/bin/btmon ${pkgs.sketchybar}/bin/sketchybar; do
      ${pkgs.sqlite}/bin/sqlite3 "$TCC_DB" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, boot_uuid) VALUES ('kTCCServiceBluetoothAlways', '$bin', 1, 2, 2, 1, 'UNUSED', 'UNUSED');" 2>/dev/null || true
    done
  '';
}
