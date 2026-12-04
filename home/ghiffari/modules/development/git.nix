{ pkgs, ... }:

let
  # Redirect GitHub SSH remotes to HTTPS only inside OpenBot agent processes
  # so agents use OpenBot's injected HTTPS token instead of prompting 1Password,
  # while normal terminal sessions continue using SSH + 1Password.
  gitOpenBotWrapper = pkgs.symlinkJoin {
    name = "git-openbot-wrapper-${pkgs.git.version}";
    paths = [ pkgs.git ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm "$out/bin/git"
      makeWrapper "${pkgs.git}/bin/git" "$out/bin/git" \
        --run 'if [ -n "''${OPENBOT_AGENT_PROCESS:-}" ]; then set -- -c url."https://github.com/".insteadOf="git@github.com:" -c url."https://github.com/".insteadOf="ssh://git@github.com/" "$@"; fi'
    '';
    meta = pkgs.git.meta;
  };
in
{
  programs.git = {
    enable = true;
    package = gitOpenBotWrapper;
    settings = {
      user = {
        name = "Hafidz Ramadhan";
        email = "hrghiffari@gmail.com";
      };
      init.defaultBranch = "main";
      pull.rebase = false;
      # Integrasi SSH commit signing dengan 1Password
      gpg.format = "ssh";
      "gpg \"ssh\"".program = "${pkgs._1password-gui}/bin/op-ssh-sign";
    };
  };
}
