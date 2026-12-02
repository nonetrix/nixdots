{den, ...}: {
  # bluez ships mpris-proxy.service and hardware.bluetooth adds it to
  # systemd.packages, so only enablement belongs here. This is what turns
  # AirPods stem presses into MPRIS actions; PipeWire's dummy AVRCP player
  # only mirrors playback status and drops Next and Previous.
  den.aspects.mprisProxy.nixos = {pkgs, ...}: {
    systemd.user.services.mpris-proxy.wantedBy = ["default.target"];

    # The headset keeps whatever playback status it saw when the AVRCP link
    # came up, so presses stay "play" until the link is rebuilt. Re-register
    # the proxy and reconnect the device after each new connection.
    systemd.user.services.mpris-proxy-refresh = {
      description = "Rebuild the Bluetooth AVRCP link for connected devices";
      wantedBy = ["default.target"];
      serviceConfig = {
        ExecStart = "${pkgs.writeShellScript "mpris-proxy-refresh" ''
          declare -A handled
          seen=""
          while true; do
            current=$(${pkgs.bluez}/bin/bluetoothctl devices Connected \
              | ${pkgs.gawk}/bin/awk '{print $2}')
            for addr in $current; do
              case " $seen " in
                *" $addr "*) continue ;;
              esac
              ${pkgs.bluez}/bin/bluetoothctl info "$addr" \
                | ${pkgs.gnugrep}/bin/grep -q 'Audio Sink' || continue
              now=$(${pkgs.coreutils}/bin/date +%s)
              last=''${handled[$addr]:-0}
              if [ $((now - last)) -gt 60 ]; then
                handled[$addr]=$now
                ${pkgs.systemd}/bin/systemctl --user restart mpris-proxy
                ${pkgs.coreutils}/bin/sleep 2
                ${pkgs.bluez}/bin/bluetoothctl disconnect "$addr" >/dev/null 2>&1
                ${pkgs.coreutils}/bin/sleep 1
                ${pkgs.bluez}/bin/bluetoothctl connect "$addr" >/dev/null 2>&1
              fi
            done
            seen=$current
            ${pkgs.coreutils}/bin/sleep 5
          done
        ''}";
        Restart = "always";
        RestartSec = 5;
      };
    };
  };
}
