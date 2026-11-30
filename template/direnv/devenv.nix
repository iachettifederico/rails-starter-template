{ pkgs, ... }:

{
  # Ruby comes from nixpkgs-ruby and follows the app's .ruby-version.
  languages.ruby = {
    enable = true;
    versionFile = ./.ruby-version;
  };

  # Headers for gems with native extensions (psych needs libyaml).
  packages = [ pkgs.libyaml ];
}
