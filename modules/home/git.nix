{ ... }:

# GitHub CLI, also used by git to log in to GitHub over HTTPS.
# The token stays in ~/.config/gh/hosts.yml (`gh auth login`); never put it here.

{
  # Needed so Home Manager writes the credential helper to ~/.config/git/config.
  # user.name / user.email stay in ~/.gitconfig.
  programs.git.enable = true;

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
    settings = {
      git_protocol = "https";
      aliases.co = "pr checkout";
    };
  };
}
