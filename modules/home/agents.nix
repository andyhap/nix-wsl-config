{ claude-code, antigravity-nix, nixpkgs-unstable, pkgs, ... }:

let
  # T3 Code only accepts Copilot CLI protocol version 4; the 1.0.61 in
  # nixpkgs 26.05 still speaks version 3.
  unstable = import nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfreePackages = [ "github-copilot-cli" ];
  };
in
{
  home.packages = [
    # Claude Code
    claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Antigravity CLI
    antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli

    # GitHub Copilot CLI (unfree)
    unstable.github-copilot-cli
  ];
}
