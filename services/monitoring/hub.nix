{ config, lib, ... }:

let
  port = 8090;
in
{
  services.beszel.hub = {
    enable = true;
    host = "127.0.0.1";
    inherit port;
    environment.HEARTBEAT_INTERVAL = "300";
    environmentFile = config.sops.templates."beszel-hub-env".path;
  };

  nixdiag.units.beszel = {
    role = "monitor";
    ports = [ port ];
    connections = map (name: {
      to = "${name}/beszel-agent";
      label = "metrics";
    }) (lib.attrNames config.nodes);
  };
}
