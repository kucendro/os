{
  config,
  lib,
  pkgs,
  me,
  ...
}:

let
  port = 8095;
  kromgo = pkgs.callPackage ./package.nix { };

  fraction = metric: query: noun: {
    query = ''(${query}) * on () group_left (total) count_values("total", count(${metric}))'';
    valueExpr = ''string(int(result)) + "/" + labels["total"] + " ${noun}"'';
    colorExpr = ''string(int(result)) == labels["total"] ? "brightgreen" : result > 0.0 ? "orange" : "red"'';
  };

  settings = {
    badges = [
      ({ id = "services"; } // fraction "probe_success" "sum(probe_success)" "up")
      ({ id = "devices"; } // fraction "iperf3_up" "sum(iperf3_up)" "reachable")
      (
        {
          id = "deploy";
        }
        // fraction "comin_deployment_info" ''
          count(
            label_replace(comin_deployment_info{status="done"}, "rev", "$1", "commit_id", "(.*)")
            and on (rev) ci_run_info{workflow="deploy"}
            unless on (node) (comin_last_eval_failed + comin_last_build_failed + comin_last_deployment_failed > 0)
          ) or vector(0)
        '' "in sync"
      )
      {
        id = "ci";
        query = ''ci_run_success{workflow="deploy"} * on () group_left (age) count_values("age", round(time() - ci_run_timestamp_seconds{workflow="deploy"}, 60))'';
        valueExpr = ''(result == 1.0 ? "passed " : "failed ") + humanizeDuration(double(labels["age"])) + " ago"'';
        colorExpr = ''result == 1.0 ? "brightgreen" : "red"'';
      }
    ];
    graphs = [
      {
        id = "deploy-duration";
        title = "Deploy CI duration";
        query = ''ci_run_duration_seconds{workflow="deploy"}'';
        maxDuration = "14d";
        legend = false;
        valueExpr = ''string(int(result / 60.0)) + "m"'';
      }
    ];
  };

  configFile = (pkgs.formats.yaml { }).generate "kromgo.yaml" settings;
in
{
  systemd.services.kromgo = {
    description = "Public badges and graphs from Prometheus";
    wantedBy = [ "multi-user.target" ];
    environment = {
      KROMGO_PROMETHEUS_URL = "http://nas.${me.domains.mesh}:${toString config.nodes.nas.mesh.ports.prometheus}";
      KROMGO_SERVER_HOST = "127.0.0.1";
      KROMGO_SERVER_PORT = toString port;
      KROMGO_METRICS_ENABLED = "false";
    };
    serviceConfig = {
      ExecStart = "${lib.getExe kromgo} -config ${configFile}";
      Restart = "on-failure";
      DynamicUser = true;
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      PrivateDevices = true;
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
      ];
    };
  };

  services.nginx = {
    appendHttpConfig = ''
      limit_req_zone $binary_remote_addr zone=kromgo:1m rate=10r/s;
    '';
    virtualHosts.${config.services.nixdiag.serve.virtualHost}.locations =
      lib.genAttrs [ "/badges/" "/graphs/" ]
        (_: {
          proxyPass = "http://127.0.0.1:${toString port}";
          extraConfig = ''
            limit_req zone=kromgo burst=20 nodelay;
          '';
        });
  };

  nixdiag.units.kromgo = {
    role = "badges";
    ports = [ port ];
    connections = [
      {
        to = "nas/prometheus";
        label = "metrics";
      }
    ];
  };
}
