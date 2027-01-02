{
  lib,
  config,
  cfg,
  pkgs,
  ...
}:
let
  homeDir = config.home.homeDirectory;
  cacheDir = "${homeDir}/.cache/theming";
  stateDir = "${homeDir}/.local/state/theming";
  current = "${stateDir}/current";
  # fidelity + --prefer: keeps hue, avoids interactive color prompt (no TTY)
  matugenFlags = "-m dark -t scheme-fidelity --prefer saturation";
in
{
  # generated files outside HM (store symlinks cannot be overwritten at runtime)
  config =
    lib.mkIf (cfg.desktop.enable && cfg.home.theming.enable && cfg.home.theming.wallpaper != null)
      {
        home.packages = [
          pkgs.unstable.matugen
          pkgs.exiftool # wallpaper tag metadata (written by wallhaven-get, read by the switcher)
          pkgs.libnotify # notify-send for wallswitch failure reports (mako displays)
          # wallswitch: copy, restart hyprpaper (pins protocol-incompatible, no IPC), re-render; fail-soft per step
          (pkgs.writeShellScriptBin "wallswitch" ''
            set -eu
            log="${cacheDir}/wallswitch.log"
            note() { command -v notify-send >/dev/null && notify-send -u critical wallswitch "$1" || true; }
            mkdir -p ${cacheDir} ${stateDir} ${homeDir}/.config/Kvantum/matugen
            if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
              echo "[$(date +%T)] error: usage: wallswitch <image> (got: $*)" >> "$log"
              note "bad arguments: $*"
              exit 1
            fi
            echo "[$(date +%T)] switching to $1" >> "$log"
            # cp inherits store mode: keep copy writable
            cp -f -- "$1" ${current} || { echo "[$(date +%T)] error: cp failed" >> "$log"; note "copy failed"; exit 1; }
            chmod 600 ${current}
            # retry: restart can race previous stop job
            ok=""
            for attempt in 1 2 3 4 5; do
              if systemctl --user restart hyprpaper.service; then
                ok=1
                break
              fi
              echo "[$(date +%T)] restart attempt $attempt failed, retrying" >> "$log"
              sleep 1
            done
            if [ -n "$ok" ]; then
              echo "[$(date +%T)] hyprpaper restarted" >> "$log"
            else
              echo "[$(date +%T)] error: hyprpaper restart failed after 5 attempts" >> "$log"
              note "hyprpaper restart failed — wallpaper may be stale"
            fi
            if ${pkgs.unstable.matugen}/bin/matugen image ${current} ${matugenFlags} >> "$log" 2>&1; then
              echo "[$(date +%T)] palette rendered" >> "$log"
            else
              echo "[$(date +%T)] error: matugen failed (see above in this log)" >> "$log"
              note "palette render failed — check $log"
            fi
          '')
          # wallhaven-get <url> [apply|download]: save to wallpaper folder, optionally switch;
          # wallhaven downloads get top tags in the filename, all tags in XMP Subject and purity in XMP Label
          (pkgs.writeShellScriptBin "wallhaven-get" ''
            set -eu
            if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
              echo "usage: wallhaven-get <url> [apply|download]" >&2
              exit 2
            fi
            url="$1"
            mode="''${2:-apply}"
            dir="${homeDir}/Pictures/Wallpapers"
            base="''${url##*/}"
            base="''${base%%\?*}"
            case "$base" in
              "" | .* | */*)
                echo "wallhaven-get: bad url: $url" >&2
                exit 1
                ;;
            esac
            name="$base"
            id=""
            case "$base" in
              wallhaven-*.*)
                id="''${base#wallhaven-}"
                id="''${id%%.*}"
                ;;
            esac
            case "$id" in
              "" | *[!A-Za-z0-9]*) id="" ;;
            esac
            mkdir -p "$dir"
            tag_args=()
            if [ -n "$id" ]; then
              old_style=""
              for f in "$dir"/wallhaven-"$id".* "$dir"/wallhaven-"$id"-*; do
                if [ -f "$f" ]; then
                  old_style="$f"
                  break
                fi
              done
              if [ -f "$dir/$name" ] || [ -n "$old_style" ]; then
                name="''${old_style:-$dir/$name}"
                name="''${name##*/}"
              else
                keyfile="''${XDG_CONFIG_HOME:-$HOME/.config}/wallhaven/api-key"
                key=""
                if [ -r "$keyfile" ]; then
                  key="$(tr -cd 'A-Za-z0-9' < "$keyfile")"
                fi
                api="https://wallhaven.cc/api/v1/w/$id"
                meta=""
                if [ -n "$key" ]; then
                  meta="$(${pkgs.curl}/bin/curl -fsSL --max-time 15 --get --data-urlencode "apikey=$key" "$api" 2>/dev/null || true)"
                else
                  meta="$(${pkgs.curl}/bin/curl -fsSL --max-time 15 "$api" 2>/dev/null || true)"
                fi
                if [ -n "$meta" ]; then
                  tags="$(${pkgs.jq}/bin/jq -r '.data.tags // [] | map(.name) | .[0:5] | join(" ")' <<< "$meta" 2>/dev/null || true)"
                  slug="$(printf '%s' "$tags" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g' | cut -c1-80 | sed -E 's/-+$//')"
                  if [ -n "$slug" ]; then
                    ext="''${base##*.}"
                    name="wallhaven-$id-$slug.$ext"
                  fi
                  while IFS= read -r tag; do
                    if [ -n "$tag" ]; then
                      tag_args+=("-Subject=$tag")
                    fi
                  done < <(${pkgs.jq}/bin/jq -r '.data.tags // [] | map(.name)[]' <<< "$meta" 2>/dev/null || true)
                  purity="$(${pkgs.jq}/bin/jq -r '.data.purity // empty' <<< "$meta" 2>/dev/null || true)"
                  case "$purity" in
                    sfw | sketchy | nsfw) tag_args+=("-XMP:Label=$purity") ;;
                  esac
                fi
              fi
            fi
            dest="$dir/$name"
            if [ ! -f "$dest" ]; then
              tmp="$dir/.$name.part"
              if ! ${pkgs.curl}/bin/curl -fsSL --retry 2 --max-time 120 -o "$tmp" "$url"; then
                rm -f "$tmp"
                echo "download failed: $url" >&2
                exit 1
              fi
              mv -f "$tmp" "$dest"
              if [ "''${#tag_args[@]}" -gt 0 ]; then
                if ! ${pkgs.exiftool}/bin/exiftool -overwrite_original -q -q "''${tag_args[@]}" "$dest" >/dev/null 2>&1; then
                  echo "wallhaven-get: could not embed tags in $dest" >&2
                fi
              fi
            fi
            if [ "$mode" = "apply" ]; then
              if ! command -v wallswitch >/dev/null; then
                echo "wallhaven-get: wallswitch not found" >&2
                exit 1
              fi
              wallswitch "$dest"
            fi
          '')
        ];

        home.file = lib.listToAttrs (
          map (p: {
            name = "Pictures/Wallpapers/${baseNameOf p}";
            value.source = p;
          }) cfg.home.theming.wallpapers
        );

        xdg.configFile."matugen/config.toml".text = ''
          [config]
          version_check = false

          [templates.palette-json]
          input_path = "${./templates/palette.json.tmpl}"
          output_path = "${cacheDir}/palette.json"

          [templates.kitty]
          input_path = "${./templates/kitty-colors.conf.tmpl}"
          output_path = "${cacheDir}/kitty-colors.conf"
          post_hook = "pkill -USR1 kitty || true"

          [templates.mako]
          input_path = "${./templates/mako.conf.tmpl}"
          output_path = "${cacheDir}/mako.conf"
          post_hook = "makoctl reload || true"

          [templates.rofi]
          input_path = "${./templates/rofi.rasi.tmpl}"
          output_path = "${cacheDir}/rofi.rasi"

          [templates.hyprlock]
          input_path = "${./templates/hyprlock-colors.conf.tmpl}"
          output_path = "${cacheDir}/hyprlock-colors.conf"

          [templates.zsh]
          input_path = "${./templates/zsh-colors.conf.tmpl}"
          output_path = "${cacheDir}/zsh-colors.conf"

          [templates.gtk3]
          input_path = "${./templates/gtk.css.tmpl}"
          output_path = "${homeDir}/.config/gtk-3.0/gtk.css"

          [templates.gtk4]
          input_path = "${./templates/gtk.css.tmpl}"
          output_path = "${homeDir}/.config/gtk-4.0/gtk.css"

          [templates.kvantum]
          input_path = "${./templates/kvantum-colors.kvconfig.tmpl}"
          output_path = "${homeDir}/.config/Kvantum/matugen/matugen.kvconfig"
        '';

        # seeds state copy once; deleting it re-seeds
        systemd.user.services.matugen-palette = {
          Unit = {
            Description = "matugen palette from the running wallpaper";
            Before = [ "hyprpaper.service" ];
            PartOf = [ "graphical-session.target" ];
          };
          Service = {
            Type = "oneshot";
            ExecStart = pkgs.writeShellScript "matugen-palette-start" ''
              mkdir -p ${stateDir} ${cacheDir} ${homeDir}/.config/Kvantum/matugen
              # install -m, not cp (store mode would break later copies)
              [ -f ${current} ] || install -m 600 ${cfg.home.theming.wallpaper} ${current}
              exec ${pkgs.unstable.matugen}/bin/matugen image ${current} ${matugenFlags}
            '';
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };

        # gate: no quickshell.service on non-hyprland hosts
        systemd.user.services.quickshell = lib.mkIf cfg.desktop.hyprland.enable {
          Unit.After = [ "matugen-palette.service" ];
        };
      };
}
