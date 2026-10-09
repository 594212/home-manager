{ config, pkgs, lib, ... }:

let
  socket = "${config.xdg.cacheHome}/mpv.sock";
  prefix = "<Control><Super>";

  # gnome: keysym under the global prefix; mpv: the same key, unprefixed, in
  # the focused mpv window.
  keys = [
    {
      gnome = "Left";
      mpv = "LEFT";
      cmd = "seek -5 exact";
    }
    {
      gnome = "Right";
      mpv = "RIGHT";
      cmd = "seek 5 exact";
    }
    {
      gnome = "Down";
      mpv = "DOWN";
      cmd = "seek -30 exact";
    }
    {
      gnome = "Up";
      mpv = "UP";
      cmd = "seek 30 exact";
    }
    {
      gnome = "space";
      mpv = "SPACE";
      cmd = "cycle pause";
    }
    {
      gnome = "comma";
      mpv = ",";
      cmd = "frame-back-step";
    }
    {
      gnome = "period";
      mpv = ".";
      cmd = "frame-step";
    }
    {
      gnome = "bracketleft";
      mpv = "[";
      cmd = "add speed -0.25";
    }
    {
      gnome = "bracketright";
      mpv = "]";
      cmd = "add speed 0.25";
    }
    {
      gnome = "BackSpace";
      mpv = "BS";
      cmd = "set speed 1.0";
    }
    {
      gnome = "minus";
      mpv = "-";
      cmd = "add volume -5";
    }
    {
      gnome = "equal";
      mpv = "=";
      cmd = "add volume 5";
    }
    {
      gnome = "m";
      mpv = "m";
      cmd = "cycle mute";
    }
    {
      gnome = "f";
      mpv = "f";
      cmd = "cycle fullscreen";
    }
    {
      gnome = "t";
      mpv = "t";
      cmd = "cycle ontop";
    }
    {
      gnome = "b";
      mpv = "b";
      cmd = "cycle border";
    }
    {
      gnome = "p";
      mpv = "p";
      cmd = "script-binding pip";
    }
    {
      gnome = "x";
      mpv = "x";
      cmd = "hide";
    }
  ];

  mpvctl = pkgs.writeShellScriptBin "mpvctl" ''
    if [ "$*" = hide ]; then
      if ${pkgs.xdotool}/bin/xdotool search --onlyvisible --class mpv >/dev/null; then
        ${pkgs.xdotool}/bin/xdotool search --onlyvisible --class mpv windowminimize %@
      else
        ${pkgs.xdotool}/bin/xdotool search --class mpv windowactivate %@
      fi
    else
      echo "$*" | ${pkgs.socat}/bin/socat - UNIX-CONNECT:${socket} >/dev/null
    fi
  '';

  dconfPath = "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings";
  id = k: "mpv-${lib.toLower k.gnome}";
in {
  # The mpv binary comes from dnf; Nix only manages its config.
  home.packages = [ mpvctl ];

  # x11egl puts mpv on XWayland: GNOME Wayland ignores `ontop` for native
  # Wayland windows.
  xdg.configFile."mpv/mpv.conf".text = ''
    gpu-context=x11egl
    hwdec=auto-safe
    keep-open=yes
    save-position-on-quit=yes
    autofit-larger=90%x90%
    osd-duration=800
    input-ipc-server=${socket}
  '';

  xdg.configFile."mpv/input.conf".text = lib.concatMapStrings (k: ''
    ${k.mpv} ${
      if k.cmd == "hide" then "run ${mpvctl}/bin/mpvctl hide" else k.cmd
    }
  '') keys + ''
    MBTN_LEFT_DBL cycle fullscreen
    WHEEL_UP add volume 5
    WHEEL_DOWN add volume -5
  '';

  xdg.configFile."mpv/scripts/pip.lua".text = ''
    local on = false
    mp.add_key_binding(nil, "pip", function()
      on = not on
      mp.set_property_number("window-scale", on and 0.4 or 1)
      mp.set_property_bool("ontop", on)
      mp.set_property_bool("border", not on)
    end)
  '';

  dconf.settings = {
    "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings =
      map (k: "/${dconfPath}/${id k}/") keys;
  } // lib.listToAttrs (map (k: {
    name = "${dconfPath}/${id k}";
    value = {
      name = "mpv ${k.cmd}";
      binding = "${prefix}${k.gnome}";
      command = "${mpvctl}/bin/mpvctl ${k.cmd}";
    };
  }) keys);
}
