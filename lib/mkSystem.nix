{
  inputs,
  overlays,
}:

name:
{
  system,
  user,
  machine ? name, # Share another machine's configuration directory
  nixUser ? user, # Use another /users config
  modules ? [ ],
  homeModules ? [ ],
}:
let
  inherit (inputs.nixpkgs) lib;

  isDarwin = system == "aarch64-darwin";
  isLinux = !isDarwin;

  nixpkgsPatches = import ../patches/nixpkgs.nix {
    inherit (inputs.nixpkgs.legacyPackages.${system}) fetchpatch;
  };

  allPatches =
    nixpkgsPatches.common ++ (if isDarwin then nixpkgsPatches.darwin else nixpkgsPatches.linux);

  patchedNixpkgs =
    if allPatches == [ ] then
      inputs.nixpkgs
    else
      inputs.nixpkgs.legacyPackages.${system}.applyPatches {
        name = "nixpkgs-patched";
        src = inputs.nixpkgs;
        patches = allPatches;
      };

  specialArgs = inputs // {
    inherit
      inputs
      isDarwin
      isLinux
      user
      nixUser
      ;
  };

  homeManagerModule =
    { config, ... }:
    {
      home-manager.useUserPackages = true;
      home-manager.useGlobalPkgs = true;
      home-manager.extraSpecialArgs = specialArgs;
      home-manager.users.${user} = {
        imports = [ (import ../users/${nixUser}/home.nix) ] ++ homeModules;
      };
    };

  baseModules = [
    ../machines/${machine}/configuration.nix
    homeManagerModule
  ]
  ++ lib.optionals isLinux [
    ../users/${user}.nix
    ../platforms
  ]
  ++ modules;

in
if isDarwin then
  inputs.darwin.lib.darwinSystem {
    inherit specialArgs system;

    modules = baseModules ++ [
      {
        nixpkgs.source = patchedNixpkgs;
        nixpkgs.overlays = [
          inputs.claude-code.overlays.default
          inputs.codex-cli.overlays.default
          overlays.default
          overlays.darwin
        ];
      }
      inputs.home-manager.darwinModules.home-manager
    ];

  }
else
  inputs.nixpkgs.lib.nixosSystem {
    inherit specialArgs system;

    modules =
      baseModules
      ++ lib.optional (allPatches != [ ]) {
        inputs.nixpkgs.flake.source = lib.mkForce patchedNixpkgs;
      }
      ++ [
        { nixpkgs.hostPlatform = lib.mkDefault system; }
        inputs.home-manager.nixosModules.home-manager
      ];
  }
