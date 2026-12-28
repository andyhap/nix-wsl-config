{ claude-code, antigravity-nix, nixpkgs-unstable, ... }:

{
  imports = [
    ../../modules/system
  ];

  time.timeZone = "Asia/Jakarta";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    extraSpecialArgs = {
      inherit claude-code antigravity-nix nixpkgs-unstable;
    };

    users.andyhap = import ../../home.nix;
  };

  system.stateVersion = "26.05";
}
