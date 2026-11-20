# Herdr desktop app for coding agents, nixGL-wrapped on midgard (see _lib/nixgl-wrap.nix)
{ ... }:
{
  den.aspects.herdr.homeManager =
    { pkgs, ... }:
    let
      # The bundled .desktop file runs a bare `herdr-app`, so PATH resolves it to this wrapper.
      herdr-wrapped = import ../../_lib/nixgl-wrap.nix {
        inherit pkgs;
        package = pkgs.herdr-desktop;
        binName = "herdr-app";
      };
    in
    {
      home.packages = [ herdr-wrapped ];
    };
}
