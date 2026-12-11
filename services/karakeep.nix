{ config, me, ... }:

let
  port = 3006;
  domain = "karakeep.${me.domains.home}";
in
{
  nixpkgs.config.permittedInsecurePackages = [ "pnpm-9.15.9" ];

  services.karakeep = {
    enable = true;
    extraEnvironment = {
      PORT = toString port;
      NEXTAUTH_URL = "https://${domain}";
      DISABLE_NEW_RELEASE_CHECK = "true";
      CRAWLER_FULL_PAGE_ARCHIVE = "true";
      CRAWLER_VIDEO_DOWNLOAD = "true";
      CRAWLER_VIDEO_DOWNLOAD_MAX_SIZE = "-1";
      OPENAI_BASE_URL = "https://openrouter.ai/api/v1";
      INFERENCE_TEXT_MODEL = "deepseek/deepseek-v4.1-flash-1017";
      INFERENCE_IMAGE_MODEL = "deepseek/deepseek-v4.1-flash-1017";
      EMBEDDING_TEXT_MODEL = "qwen/qwen3-embedding-8b";
    };
    environmentFile = config.sops.templates.karakeep-env.path;
  };

  nixdiag.units.karakeep.ports = [ port ];

  systemd = {
    tmpfiles.rules = [
      "d /mnt/data/karakeep 0700 karakeep karakeep -"
    ];

    services = {
      karakeep-init.unitConfig.RequiresMountsFor = [ "/var/lib/karakeep" ];
      karakeep-workers.unitConfig.RequiresMountsFor = [ "/var/lib/karakeep" ];
      karakeep-web.unitConfig.RequiresMountsFor = [ "/var/lib/karakeep" ];
    };
  };

  fileSystems."/var/lib/karakeep" = {
    device = "/mnt/data/karakeep";
    fsType = "none";
    options = [ "bind" ];
  };

  mesh.ports.karakeep = port;
}
