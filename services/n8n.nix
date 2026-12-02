{
  config,
  lib,
  me,
  ...
}:

let
  port = 5678;
  names = lib.splitString " " me.fullName;
in
{
  services.n8n = {
    enable = true;
    environment = {
      N8N_PORT = port;
      N8N_EDITOR_BASE_URL = "https://n8n.${me.domains.home}/";
      WEBHOOK_URL = "https://n8n.${me.domains.root}/";
      N8N_PROXY_HOPS = 1;
      N8N_INSTANCE_OWNER_MANAGED_BY_ENV = true;
      N8N_INSTANCE_OWNER_EMAIL = me.emails.personal;
      N8N_INSTANCE_OWNER_FIRST_NAME = lib.head names;
      N8N_INSTANCE_OWNER_LAST_NAME = lib.last names;
      N8N_INSTANCE_OWNER_PASSWORD_HASH_FILE = config.sops.secrets.password_hash_bcrypt.path;
    };
  };

  nixdiag.units.n8n.ports = [ port ];

  systemd.tmpfiles.rules = [
    "d /mnt/data/n8n 0700 - - -"
  ];

  fileSystems."/var/lib/private/n8n" = {
    device = "/mnt/data/n8n";
    fsType = "none";
    options = [ "bind" ];
  };

  systemd.services.n8n.unitConfig.RequiresMountsFor = [ "/var/lib/private/n8n" ];

  mesh.ports.n8n = port;
}
