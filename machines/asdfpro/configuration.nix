{
  config,
  pkgs,
  user,
  ...
}:

let
  sshAdd = pkgs.writeShellApplication {
    name = "ssh-add-start";
    text = builtins.readFile ./ssh-add.sh;
  };
  sshAgentShellInit = ''
    if [ ! -S "''${SSH_AUTH_SOCK:-}" ] && [ -S "$HOME/.ssh/agent.sock" ]; then
      export SSH_AUTH_SOCK="$HOME/.ssh/agent.sock"
    fi
  '';
in
{
  imports = [
    ../../modules/nix.nix
    ./builders
    ./defaults.nix
  ];

  users.users.${user} = {
    home = "/Users/${user}";
    openssh.authorizedKeys.keys = [
      "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBFQ1wc3Gq+BQ0+++gBbTmROemSby/8MNKqBCHrM7nbcS8Il4qh2We+o4Ei+jZA9LxHdCHcuBNxpAHJRn94VvyUw= asdfx"
    ];
  };

  environment.systemPackages = with pkgs; [
    anki-bin

    # Local inference engine (macOS 26.4+).
    splash
    splash-app
  ];

  services.blackhole.enable = true;

  programs.airband = {
    enable = true;
    autostart = true;
  };

  programs.hex = {
    enable = true;
    autostart = true;
    shortcut = "right-option";
    model = "whisper_large_v3_turbo";
  };

  environment.variables = {
    EDITOR = "nvim";
    # Fix ghostty shell integration: https://github.com/ghostty-org/ghostty/discussions/2832
    XDG_DATA_DIRS = [ "$GHOSTTY_SHELL_INTEGRATION_XDG_DIR" ];
  };

  services.nix-daemon = {
    logFile = "/var/log/nix-daemon.log";
    tempDir = "/tmp";
  };

  # Only for legacy channel stuff, i.e. <nixpkgs>
  nix.nixPath = [
    "nixpkgs=${config.nix.registry.stable.flake}"
    "stable=${config.nix.registry.stable.flake}"
  ];

  nix.gc.interval = {
    Weekday = 1;
    Hour = 0;
    Minute = 0;
  };

  nix.extraOptions = ''
    darwin-log-sandbox-violations = true # Log sandbox violations to /var/log/nix/sandbox.log
    extra-experimental-features = configurable-impure-env
    # Pass custom certs to the daemon
    # ssl-cert-file = /etc/nix/macos-keychain.crt
  '';

  # Test MITM SSL certificate setups, like ZScaler, with mitmproxy.
  # security.pki.certificateFiles = [ "/etc/ssl/mitmproxy-ca-cert.pem" ];
  # security.pki.installCACerts = true;

  # Try enabling sandboxing on macOS.
  # nix.settings.sandbox = "relaxed";
  nix.settings.sandbox = false;

  # Remote shells do not inherit the GUI login's SSH agent socket.
  environment.extraInit = sshAgentShellInit;
  programs.bash.interactiveShellInit = sshAgentShellInit;
  programs.zsh.enable = true;
  programs.zsh.shellInit = sshAgentShellInit;
  programs.fish.enable = true;
  programs.fish.shellInit = ''
    if not test -S "$SSH_AUTH_SOCK"; and test -S "$HOME/.ssh/agent.sock"
      set -gx SSH_AUTH_SOCK "$HOME/.ssh/agent.sock"
    end
  '';
  # Work around incorrect order in PATH. These paths need to come before
  # the system ones.
  # https://github.com/LnL7/nix-darwin/issues/122
  programs.fish.loginShellInit = ''
    fish_add_path --move --prepend --path /run/current-system/sw/bin /nix/var/nix/profiles/default/bin

    # Add UTM and utmctl commands
    fish_add_path /Applications/UTM.app/Contents/MacOS/

    set -x PINENTRY_USER_DATA "USE_MAC=1"
  '';

  security.pam.services.sudo_local = {
    touchIdAuth = true;
    reattach = true;
  };

  launchd.user.agents = {
    "ssh-add" = {
      serviceConfig = {
        ProgramArguments = [ "${sshAdd}/bin/ssh-add-start" ];
        RunAtLoad = true;
        StandardOutPath = "/Users/${user}/.ssh/ssh-add.log";
        StandardErrorPath = "/Users/${user}/.ssh/ssh-add.log";
      };
    };
    "xdr-boost" = {
      serviceConfig = {
        ProgramArguments = [ "${pkgs.xdr-boost}/bin/xdr-boost" ];
        KeepAlive = true;
        ProcessType = "Interactive";
      };
    };
  };

  # Required by launchd.user.agents.
  system.primaryUser = user;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 5;
}
