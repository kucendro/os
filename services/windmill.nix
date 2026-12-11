let
  port = 8001;
in
{
  services.windmill = {
    enable = true;
    serverPort = port;
  };

  nixdiag.units.windmill.ports = [ port ];

  mesh.ports.windmill = port;
}
