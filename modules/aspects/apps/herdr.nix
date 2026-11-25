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

      # A shell that starts in a terminal still labelled claude.session replaced a lost Claude (see claudecode.nix)
      programs.fish.interactiveShellInit = ''
        if set -q HC_TERMINAL_ID; and command -q hc; and command -q claude
            set -l session_id (timeout 5 hc get $HC_TERMINAL_ID 2>/dev/null | ${pkgs.jq}/bin/jq -r '.labels["claude.session"] // empty')
            if test -n "$session_id"
                # Cleared first so a failed resume does not retry in every new shell; the resumed session records it again
                hc label $HC_TERMINAL_ID claude.session= >/dev/null 2>&1
                claude --resume $session_id
            end
        end
      '';
    };
}
