# Temporal CLI tooling
{ ... }:
{
  den.aspects.temporal.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # galaxy-io's Temporal TUI; nixpkgs' `tempo` is Grafana's unrelated trace store
      tempo = pkgs.buildGoModule rec {
        pname = "tempo";
        version = "0.1.15";

        src = pkgs.fetchFromGitHub {
          owner = "galaxy-io";
          repo = "tempo";
          tag = "v${version}";
          hash = "sha256-+RYK+7dzlE+EF4Ra+Younz4uouqYczLR+j8IbplsYDE=";
        };

        vendorHash = "sha256-NqDIsH4P1KzGMewmPq0R9uIxi+XxBF1/2HSVEl90Jb0=";

        subPackages = [ "cmd/tempo" ];

        # The self-updater replaces its own binary, which the read-only Nix store forbids
        postPatch = ''
          substituteInPlace internal/view/app.go --replace-fail "go a.checkForUpdates()" ""
        '';

        ldflags = [
          "-s"
          "-w"
          "-X github.com/galaxy-io/tempo/internal/update.Version=${version}"
        ];

        meta = {
          description = "Terminal UI for Temporal";
          homepage = "https://github.com/galaxy-io/tempo";
          license = lib.licenses.mit;
          mainProgram = "tempo";
        };
      };
    in
    {
      home.packages = [
        pkgs.temporal-cli
        tempo
      ];
    };
}
