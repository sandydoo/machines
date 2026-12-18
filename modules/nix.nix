# Nix settings that the NixOS machines and the Macs share.
{
  inputs,
  pkgs,
  user,
  ...
}:

{
  nix.package = pkgs.nixVersions.latest;

  nix.registry = {
    # Stable: pinned stable channel
    stable.flake = inputs.nixpkgs;
    # Nightly: unpinned unstable
    nightly.to = {
      owner = "NixOS";
      ref = "nixpkgs-unstable";
      repo = "nixpkgs";
      type = "github";
    };
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    connect-timeout = 1;
    http-connections = 75; # This also controls the thread pool size when querying caches
    keep-derivations = true;
    keep-going = true;
    keep-outputs = false;
    log-lines = 50; # Number of lines to show when builds fail
    show-trace = true;
    warn-dirty = false;

    trusted-users = [ user ];
    substituters = [
      "https://nix-community.cachix.org?priority=41"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  # Periodically run the store optimizer.
  # auto-optimise-store is known to corrupt the store.
  nix.optimise.automatic = true;

  # The schedule is set per platform: the option names are different.
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };

  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.allowBroken = true;
}
