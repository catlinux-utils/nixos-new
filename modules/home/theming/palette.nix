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
  # fidelity keeps hue; index 0 picks the most dominant source color (no TTY prompt)
  matugenFlags = "-m dark -t scheme-fidelity --source-color-index 0";
in
{
  # generated files outside HM (store symlinks cannot be overwritten at runtime)
  config =
    lib.mkIf (cfg.desktop.enable && cfg.home.theming.enable && cfg.home.theming.wallpaper != null)
      {
        home.packages = [
          pkgs.unstable.matugen
          pkgs.imagemagick # walltrim crops wallpapers to the monitor aspect ratio
          pkgs.exiftool # wallpaper tag metadata (written by wallhaven-get, read by the switcher)
          pkgs.libnotify # notify-send for wallswitch failure reports (mako displays)
          # walltrim <input> <output> [<width>x<height>] [<w>x<h>+<x>+<y>]:
          # crop the explicit region if given, else center-crop to the monitor
          # aspect ratio (preserving resolution), or copy unchanged when it already fits;
          # target defaults to the focused Hyprland monitor
          (pkgs.writeShellScriptBin "walltrim" ''
            set -eu
            if [ "$#" -lt 2 ] || [ "$#" -gt 4 ]; then
              echo "usage: walltrim <input> <output> [<width>x<height>] [<w>x<h>+<x>+<y>]" >&2
              exit 2
            fi
            src="$1"
            out="$2"
            target="''${3:-}"
            crop="''${4:-}"
            if [ ! -f "$src" ]; then
              echo "walltrim: no such file: $src" >&2
              exit 1
            fi
            mkdir -p "$(dirname "$out")"
            if [ -z "$crop" ]; then
              if [ -z "$target" ] && command -v hyprctl >/dev/null 2>&1; then
                target="$(hyprctl monitors -j 2>/dev/null | ${pkgs.jq}/bin/jq -r '([.[] | select(.focused == true)][0] // .[0]) | "\(.width)x\(.height)"' 2>/dev/null || true)"
              fi
              case "$target" in
                [0-9]*x[0-9]*) ;;
                *)
                  cp -f -- "$src" "$out"
                  exit 0
                  ;;
              esac
              tw="''${target%%x*}"
              th="''${target#*x}"
              case "$tw$th" in
                *[!0-9]* | "")
                  cp -f -- "$src" "$out"
                  exit 0
                  ;;
              esac
            fi
            dims="$(${pkgs.imagemagick}/bin/magick identify -format '%w %h' "''${src}[0]" 2>/dev/null | head -n1 || true)"
            iw="''${dims%% *}"
            ih="''${dims##* }"
            case "$iw$ih" in
              *[!0-9]* | "")
                cp -f -- "$src" "$out"
                exit 0
                ;;
            esac
            geo=""
            if [ -n "$crop" ]; then
              case "$crop" in
                *x*+*+*)
                  cw="''${crop%%x*}"
                  rest="''${crop#*x}"
                  ch="''${rest%%+*}"
                  rest="''${rest#*+}"
                  cx="''${rest%%+*}"
                  cy="''${rest#*+}"
                  ;;
                *)
                  echo "walltrim: bad crop: $crop" >&2
                  exit 2
                  ;;
              esac
              for part in "$cw" "$ch" "$cx" "$cy"; do
                case "$part" in
                  "" | *[!0-9]*)
                    echo "walltrim: bad crop: $crop" >&2
                    exit 2
                    ;;
                esac
              done
              if [ "$cw" -lt 1 ] || [ "$ch" -lt 1 ] || [ "$cx" -lt 0 ] || [ "$cy" -lt 0 ] || [ $((cx + cw)) -gt "$iw" ] || [ $((cy + ch)) -gt "$ih" ]; then
                echo "walltrim: crop out of bounds: $crop (image ''${iw}x''${ih})" >&2
                exit 2
              fi
              if [ "$cx" -eq 0 ] && [ "$cy" -eq 0 ] && [ "$cw" -eq "$iw" ] && [ "$ch" -eq "$ih" ]; then
                geo="same"
              else
                geo="$cw $ch $cx $cy"
              fi
            else
              geo="$(awk -v iw="$iw" -v ih="$ih" -v tw="$tw" -v th="$th" 'BEGIN {
                l = iw * th; r = ih * tw;
                d = l - r; if (d < 0) d = -d;
                m = l < r ? l : r;
                if (d * 1000 <= m) { print "same"; exit }
                if (l > r) { cw = int(ih * tw / th + 0.5); ch = ih; }
                else { cw = iw; ch = int(iw * th / tw + 0.5); }
                if (cw > iw) cw = iw;
                if (ch > ih) ch = ih;
                if (cw < 1) cw = 1;
                if (ch < 1) ch = 1;
                x = int((iw - cw) / 2); y = int((ih - ch) / 2);
                print cw, ch, x, y;
              }')"
            fi
            if [ "$geo" = "same" ]; then
              cp -f -- "$src" "$out"
              exit 0
            fi
            set -- $geo
            cw="$1"
            ch="$2"
            x="$3"
            y="$4"
            case "''${src##*.}" in
              [Jj][Pp][Gg] | [Jj][Pp][Ee][Gg]) fmt="jpeg" ;;
              [Ww][Ee][Bb][Pp]) fmt="webp" ;;
              [Gg][Ii][Ff]) fmt="gif" ;;
              [Bb][Mm][Pp]) fmt="bmp" ;;
              *) fmt="png" ;;
            esac
            tmp="''${out}.trim.$$"
            trap 'rm -f -- "$tmp"' EXIT
            case "$fmt" in
              png) magick_args=(-define png:compression-level=1) ;;
              jpeg | webp) magick_args=(-quality 95) ;;
              *) magick_args=() ;;
            esac
            if ! ${pkgs.imagemagick}/bin/magick "''${src}[0]" -crop "''${cw}x''${ch}+''${x}+''${y}" +repage "''${magick_args[@]}" "$fmt:$tmp" >/dev/null 2>&1; then
              rm -f -- "$tmp"
              cp -f -- "$src" "$out"
              echo "walltrim: could not crop $src, copied original" >&2
              exit 0
            fi
            mv -f -- "$tmp" "$out"
          '')
          # wallcrop-save <key> <w>x<h>+<x>+<y>: remember a crop region per wallpaper
          (pkgs.writeShellScriptBin "wallcrop-save" ''
            set -eu
            if [ "$#" -ne 2 ] || [ -z "$2" ]; then
              echo "usage: wallcrop-save <key> <w>x<h>+<x>+<y>" >&2
              exit 2
            fi
            key="$1"
            crop="$2"
            file="${stateDir}/crops.json"
            mkdir -p "$(dirname "$file")"
            base="$(${pkgs.jq}/bin/jq -c '.' "$file" 2>/dev/null || printf '{}')"
            tmp="''${file}.tmp.$$"
            trap 'rm -f -- "$tmp"' EXIT
            printf '%s' "$base" | ${pkgs.jq}/bin/jq --arg k "$key" --arg c "$crop" '.[$k] = $c' > "$tmp"
            mv -f -- "$tmp" "$file"
          '')
          # wallswitch: trim to monitor aspect, restart hyprpaper (pins protocol-incompatible, no IPC), re-render; fail-soft per step
          (pkgs.writeShellScriptBin "wallswitch" ''
            set -eu
            log="${cacheDir}/wallswitch.log"
            note() { command -v notify-send >/dev/null && notify-send -u critical wallswitch "$1" || true; }
            mkdir -p ${cacheDir} ${stateDir} ${homeDir}/.config/Kvantum/matugen
            if [ "$#" -lt 1 ] || [ "$#" -gt 3 ] || [ ! -f "$1" ]; then
              echo "[$(date +%T)] error: usage: wallswitch <image> [<width>x<height>] [<w>x<h>+<x>+<y>] (got: $*)" >> "$log"
              note "bad arguments: $*"
              exit 1
            fi
            target="''${2:-}"
            crop="''${3:-}"
            src_key="$(realpath -s -- "$1" 2>/dev/null || printf '%s' "$1")"
            if [ -z "$crop" ] && [ -r ${stateDir}/crops.json ]; then
              crop="$(${pkgs.jq}/bin/jq -r --arg k "$src_key" '.[$k] // empty' ${stateDir}/crops.json 2>/dev/null || true)"
            fi
            echo "[$(date +%T)] switching to $1" >> "$log"
            mkdir -p "${cacheDir}/trim"
            cache_key="$(printf '%s|%s|%s' "$src_key" "$target" "$crop" | ${pkgs.coreutils}/bin/sha256sum | cut -d' ' -f1)"
            cache_file="${cacheDir}/trim/$cache_key"
            if [ -f "$cache_file" ] && [ ! "$1" -nt "$cache_file" ]; then
              cp -f -- "$cache_file" ${current} || { echo "[$(date +%T)] error: copy failed" >> "$log"; note "copy failed"; exit 1; }
            else
              tmp_cache="''${cache_file}.tmp.$$"
              if walltrim "$1" "$tmp_cache" "$target" "$crop"; then
                mv -f -- "$tmp_cache" "$cache_file"
                cp -f -- "$cache_file" ${current} || { echo "[$(date +%T)] error: copy failed" >> "$log"; note "copy failed"; exit 1; }
              else
                rm -f -- "$tmp_cache"
                echo "[$(date +%T)] error: trim failed" >> "$log"
                note "copy failed"
                exit 1
              fi
            fi
            if [ -n "$crop" ]; then
              wallcrop-save "$src_key" "$crop" || true
            fi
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
          # wallhaven-get <url> [apply|download] [<width>x<height>] [<w>x<h>+<x>+<y>]: save to wallpaper folder, optionally switch;
          # wallhaven downloads get top tags in the filename, all tags in XMP Subject and purity in XMP Label
          (pkgs.writeShellScriptBin "wallhaven-get" ''
            set -eu
            if [ "$#" -lt 1 ] || [ "$#" -gt 4 ]; then
              echo "usage: wallhaven-get <url> [apply|download] [<width>x<height>] [<w>x<h>+<x>+<y>]" >&2
              exit 2
            fi
            url="$1"
            mode="''${2:-apply}"
            target="''${3:-}"
            crop="''${4:-}"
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
              wallswitch "$dest" "$target" "$crop"
              if [ -n "$crop" ]; then
                wallcrop-save "$url" "$crop" || true
              fi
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
              [ -f ${stateDir}/crops.json ] || printf '{}\n' > ${stateDir}/crops.json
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
