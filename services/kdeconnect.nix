{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.kdeconnect;
  inherit (config.services.kdeconnectRunCommands) commands;

  mkId =
    name:
    let
      h = builtins.hashString "md5" name;
      s = builtins.substring;
    in
    "${s 0 8 h}_${s 8 4 h}_${s 12 4 h}_${s 16 4 h}_${s 20 12 h}";

  commandsJson = builtins.toJSON (
    lib.mapAttrs' (name: command: lib.nameValuePair (mkId name) { inherit command name; }) commands
  );

  commandsByteArray = "@ByteArray(${builtins.replaceStrings [ ''"'' ] [ ''\"'' ] commandsJson})";

  runCommandConfig = pkgs.writeText "kdeconnect_runcommand_config" ''
    [General]
    commands="${commandsByteArray}"
  '';

  setGeneral = ''${lib.getExe pkgs.crudini} --ini-options=nospace --set "$HOME/.config/kdeconnect/config" General'';
in
{
  options.services = {
    kdeconnect.customDevices = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      example = [ "100.64.0.3" ];
      description = ''
        Addresses kdeconnect announces itself to by unicast, on top of its LAN
        broadcast. Literal IPs only, kdeconnect drops hostnames as invalid.
        Patched into ~/.config/kdeconnect/config on activation together with
        the Bluetooth backend switched off; keys the daemon owns stay untouched.
      '';
    };

    kdeconnectRunCommands.commands = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = {
        "LOCK" = "noctalia msg session lock";
      };
      description = ''
        Declarative kdeconnect "run command" entries, as name -> shell command.
        kdeconnect stores these per paired device under a dynamically-created
        device-id dir with no shared location, so the generated config is written
        into every existing device dir on activation. Devices paired after a
        switch pick it up on the next switch.
      '';
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      home.activation.kdeconnectConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run mkdir -p "$HOME/.config/kdeconnect"
        run ${setGeneral} customDevices ${lib.escapeShellArg (lib.concatStringsSep ", " cfg.customDevices)}
        run ${setGeneral} disabled_providers_v2 'bluetooth, loopback'
      '';
    })

    (lib.mkIf (commands != { }) {
      home.activation.kdeconnectRunCommands = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        kdeDir="$HOME/.config/kdeconnect"
        if [ -d "$kdeDir" ]; then
          for dev in "$kdeDir"/*/; do
            [ -d "$dev" ] || continue
            run mkdir -p "''${dev}kdeconnect_runcommand"
            run install -m644 ${runCommandConfig} "''${dev}kdeconnect_runcommand/config"
          done
        fi
      '';
    })
  ];
}
