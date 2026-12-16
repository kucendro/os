{
  lib,
  pkgs,
  me,
  ...
}:

let
  mkLauncher =
    phoneName: phone:
    let
      name = "mirror-${phoneName}";
      address = phone.ip;
      launcher = pkgs.writeShellApplication {
        inherit name;
        runtimeInputs = [
          pkgs.android-tools
          pkgs.coreutils
          pkgs.scrcpy
        ];
        text = ''
          export SDL_VIDEODRIVER=wayland
          export SDL_APP_ID=scrcpy
          serial=${address}:5555

          attach() {
            case "$(adb connect "$serial")" in
              "connected to"* | "already connected to"*) timeout 5 adb -s "$serial" wait-for-device ;;
              *) return 1 ;;
            esac
          }

          rearm() {
            adb -d get-state >/dev/null 2>&1 || return 1
            adb -d tcpip 5555 >/dev/null
            for _ in 1 2 3 4 5; do
              sleep 1
              attach && return 0
            done
            return 1
          }

          attach || rearm || {
            echo "${name}: no adb on $serial; if the phone rebooted, plug it in over USB and run ${name} again" >&2
            exit 1
          }
          exec scrcpy -s "$serial" "$@"
        '';
      };
    in
    [
      launcher
      (pkgs.makeDesktopItem {
        inherit name;
        desktopName = name;
        comment = "Mirror ${phoneName} (${address}) over the network";
        exec = lib.getExe launcher;
        icon = "phone";
        categories = [ "Utility" ];
      })
    ];

  androidPhones = lib.filterAttrs (_: phone: phone.os == "android") me.phones;
in
{
  environment.systemPackages = lib.concatLists (lib.mapAttrsToList mkLauncher androidPhones);
}
