pragma Singleton
import QtQuick
import Quickshell

Singleton {
    function tempColor(t) {
        return t >= 85 ? Theme.barUrgent : (t >= 70 ? Theme.barWarn : Theme.barText);
    }

    function cpuColor(u) {
        return u >= 85 ? Theme.barUrgent : (u >= 70 ? Theme.barWarn : Theme.barText);
    }

    function memColor(u) {
        return u >= 90 ? Theme.barUrgent : (u >= 75 ? Theme.barWarn : Theme.barText);
    }

    function batteryColor(p, charging) {
        if (charging)
            return Theme.barText;
        return p <= 15 ? Theme.barUrgent : (p <= 30 ? Theme.barWarn : Theme.barText);
    }

    // icons get the stronger accent variant of the same status colors
    function tempIconColor(t) {
        return t >= 85 ? Theme.barUrgent : (t >= 70 ? Theme.barWarn : Theme.barIcon);
    }

    function cpuIconColor(u) {
        return u >= 85 ? Theme.barUrgent : (u >= 70 ? Theme.barWarn : Theme.barIcon);
    }

    function memIconColor(u) {
        return u >= 90 ? Theme.barUrgent : (u >= 75 ? Theme.barWarn : Theme.barIcon);
    }

    function batteryIconColor(p, charging) {
        if (charging)
            return Theme.barIcon;
        return p <= 15 ? Theme.barUrgent : (p <= 30 ? Theme.barWarn : Theme.barIcon);
    }

    function batteryIcon(p, charging) {
        if (charging)
            return "󰂄";
        if (p <= 15)
            return "󰂃";
        if (p <= 10)
            return "󰁺";
        if (p <= 20)
            return "󰁻";
        if (p <= 30)
            return "󰁼";
        if (p <= 40)
            return "󰁽";
        if (p <= 50)
            return "󰁾";
        if (p <= 60)
            return "󰁿";
        if (p <= 70)
            return "󰂀";
        if (p <= 80)
            return "󰂁";
        if (p <= 90)
            return "󰂂";
        return "󰂎";
    }

    function volumeIcon(muted, v) {
        if (muted)
            return "󰖁";
        if (v >= 0.5)
            return "󰕾";
        if (v >= 0.2)
            return "󰖀";
        return "󰕿";
    }

    function micIcon(muted) {
        return muted ? "󰍭" : "󰍬";
    }

    function cpuIcon(u) {
        if (u >= 85)
            return "󰀦";
        if (u >= 70)
            return "󰓅";
        return "󰻠";
    }

    function memIcon(u) {
        if (u >= 90)
            return "󰀦";
        return "󰍛";
    }

    function tempIcon(t) {
        if (t >= 85)
            return "󰸁";
        if (t >= 70)
            return "󱃂";
        return "󰔏";
    }

    function bindMods(modmask) {
        var mods = [];
        if (modmask & 64)
            mods.push("SUPER");
        if (modmask & 4)
            mods.push("CTRL");
        if (modmask & 8)
            mods.push("ALT");
        if (modmask & 1)
            mods.push("SHIFT");
        if (modmask & 2)
            mods.push("CAPS");
        if (modmask & 16)
            mods.push("MOD2");
        if (modmask & 32)
            mods.push("MOD3");
        if (modmask & 128)
            mods.push("MOD5");
        return mods;
    }

    function bindKey(key) {
        var aliases = {
            "mouse:272": "Left Mouse",
            "mouse:273": "Right Mouse",
            "mouse_down": "Scroll Down",
            "mouse_up": "Scroll Up",
            "XF86AudioRaiseVolume": "Volume Up",
            "XF86AudioLowerVolume": "Volume Down",
            "XF86AudioMute": "Mute",
            "XF86AudioMicMute": "Mic Mute",
            "XF86MonBrightnessUp": "Brightness Up",
            "XF86MonBrightnessDown": "Brightness Down",
            "XF86AudioNext": "Next Track",
            "XF86AudioPrev": "Previous Track",
            "XF86AudioPlay": "Play",
            "XF86AudioPause": "Pause"
        };
        if (aliases[key] !== undefined)
            return aliases[key];
        if (key.length === 1)
            return key.toUpperCase();
        if (key.length > 1)
            return key.charAt(0).toUpperCase() + key.slice(1);
        return key;
    }

    function bindCombo(bind) {
        var parts = bindMods(bind.modmask);
        var key = bindKey(bind.key || "");
        if (key !== "")
            parts.push(key);
        return parts.join(" + ");
    }

    function bindAction(dispatcher) {
        var name = dispatcher || "";
        var m = /\(([^)]*)\)/.exec(name);
        if (m)
            name = m[1];
        var labels = {
            "close": "Close window",
            "kill": "Kill window",
            "exec_cmd": "Exec",
            "exec_raw": "Exec",
            "float": "Toggle float",
            "fullscreen": "Toggle fullscreen",
            "focus": "Focus",
            "move": "Move",
            "layout": "Layout",
            "drag": "Drag window",
            "resize": "Resize window"
        };
        if (labels[name] !== undefined)
            return labels[name];
        return name.replace(/_/g, " ");
    }

    // canonical id used to match a hyprctl bind against parsed hyprland.lua entries
    function bindId(bind) {
        var parts = bindMods(bind.modmask);
        parts.push((bind.key || "").toLowerCase());
        return parts.join("+");
    }

    // parse hl.bind(...) calls out of hyprland.lua for verbose action labels;
    // hyprctl only exposes the dispatcher name + a numeric lua arg handle
    function parseLuaBinds(src) {
        var order = ["SUPER", "CTRL", "ALT", "SHIFT", "CAPS", "MOD2", "MOD3", "MOD5"];

        function canonicalCombo(s) {
            var tokens = s.split("+");
            var mods = [];
            var key = "";
            for (var i = 0; i < tokens.length; i++) {
                var t = tokens[i].trim();
                if (t === "")
                    continue;
                var up = t.toUpperCase();
                if (order.indexOf(up) !== -1 && i < tokens.length - 1)
                    mods.push(up);
                else
                    key = t.toLowerCase();
            }
            var parts = [];
            for (var j = 0; j < order.length; j++)
                if (mods.indexOf(order[j]) !== -1)
                    parts.push(order[j]);
            parts.push(key);
            return parts.join("+");
        }

        function expandLoops(text) {
            var re = /for\s+(\w+)\s*=\s*(\d+)\s*,\s*(\d+)\s+do([\s\S]*?)\bend\b/g;
            return text.replace(re, function(_, v, a, b, body) {
                var out = "";
                for (var n = parseInt(a, 10); n <= parseInt(b, 10); n++) {
                    var chunk = body.replace(new RegExp("\\b" + v + "\\b", "g"), String(n));
                    var subs = {};
                    chunk = chunk.replace(/local\s+(\w+)\s*=\s*(\d+)(?:\s*%\s*(\d+))?[^\n]*/g, function(_, name, num, mod) {
                        var val = parseInt(num, 10);
                        if (mod !== undefined)
                            val = val % parseInt(mod, 10);
                        subs[name] = String(val);
                        return "";
                    });
                    for (var name in subs)
                        chunk = chunk.replace(new RegExp("\\b" + name + "\\b", "g"), subs[name]);
                    out += chunk;
                }
                return out;
            });
        }

        function findCalls(text) {
            var calls = [];
            var idx = 0;
            while ((idx = text.indexOf("hl.bind(", idx)) !== -1) {
                var start = idx + "hl.bind(".length;
                var depth = 1;
                var i = start;
                var inStr = null;
                for (; i < text.length; i++) {
                    var c = text[i];
                    if (inStr) {
                        if (c === "\\") {
                            i++;
                            continue;
                        }
                        if (c === inStr)
                            inStr = null;
                        continue;
                    }
                    if (c === '"' || c === "'") {
                        inStr = c;
                        continue;
                    }
                    if (c === "(")
                        depth++;
                    else if (c === ")") {
                        depth--;
                        if (depth === 0)
                            break;
                    }
                }
                calls.push(text.slice(start, i));
                idx = i;
            }
            return calls;
        }

        function splitArgs(s) {
            var args = [];
            var depth = 0;
            var inStr = null;
            var cur = "";
            for (var i = 0; i < s.length; i++) {
                var c = s[i];
                if (inStr) {
                    cur += c;
                    if (c === "\\") {
                        cur += s[++i] || "";
                        continue;
                    }
                    if (c === inStr)
                        inStr = null;
                    continue;
                }
                if (c === '"' || c === "'") {
                    inStr = c;
                    cur += c;
                    continue;
                }
                if (c === "(" || c === "{" || c === "[")
                    depth++;
                else if (c === ")" || c === "}" || c === "]")
                    depth--;
                if (c === "," && depth === 0) {
                    args.push(cur.trim());
                    cur = "";
                    continue;
                }
                cur += c;
            }
            if (cur.trim() !== "")
                args.push(cur.trim());
            return args;
        }

        function unquote(p) {
            return p.slice(1, -1).replace(/\\(["'\\])/g, "$1");
        }

        function evalStringExpr(expr) {
            var parts = expr.split("..");
            var out = "";
            for (var i = 0; i < parts.length; i++) {
                var p = parts[i].trim();
                if ((p[0] === '"' && p[p.length - 1] === '"') || (p[0] === "'" && p[p.length - 1] === "'"))
                    out += unquote(p);
                else if (/^\d+$/.test(p))
                    out += p;
                else
                    return null;
            }
            return out;
        }

        function parseTable(t) {
            var obj = {};
            var inner = t.trim().replace(/^\{/, "").replace(/\}$/, "");
            var args = splitArgs(inner);
            for (var i = 0; i < args.length; i++) {
                var m = /^(\w+)\s*=\s*([\s\S]+)$/.exec(args[i]);
                if (!m)
                    continue;
                var v = m[2].trim();
                if ((v[0] === '"' && v[v.length - 1] === '"') || (v[0] === "'" && v[v.length - 1] === "'"))
                    obj[m[1]] = unquote(v);
                else
                    obj[m[1]] = v;
            }
            return obj;
        }

        function action(label, category, detail) {
            return {
                "label": label,
                "category": category,
                "detail": detail || ""
            };
        }

        function describeCommand(cmd) {
            var trimmed = (cmd || "").trim();
            var detail = trimmed;
            if (/qs\s+ipc\s+call\s+shell\s+toggleIdle/.test(trimmed))
                return action("Toggle idle inhibit", "System", detail);
            if (/qs\s+ipc\s+call\s+shell\s+toggleBinds/.test(trimmed))
                return action("Show keybinds", "System", detail);
            if (/qs\s+ipc\s+call\s+shell\s+toggleWallhaven/.test(trimmed))
                return action("Wallhaven browser", "Applications", detail);
            if (/hyprshutdown|uwsm\s+stop/.test(trimmed))
                return action("Shutdown / session menu", "System", detail);
            if (/loginctl\s+lock-session/.test(trimmed))
                return action("Lock screen", "System", detail);
            if (/hyprshot/.test(trimmed))
                return action("Screenshot region", "System", detail);
            if (/killall\s+rofi|rofi\s+(-show\s+)?drun|rofi\s+/.test(trimmed))
                return action("Application launcher", "Applications", detail);
            if (/playerctl\s+next/.test(trimmed))
                return action("Next track", "Media & devices", detail);
            if (/playerctl\s+previous/.test(trimmed))
                return action("Previous track", "Media & devices", detail);
            if (/playerctl\s+play-pause/.test(trimmed))
                return action("Play / pause", "Media & devices", detail);
            if (/wpctl\s+set-volume.*5%\+/.test(trimmed))
                return action("Volume up", "Media & devices", detail);
            if (/wpctl\s+set-volume.*5%-/.test(trimmed))
                return action("Volume down", "Media & devices", detail);
            if (/wpctl\s+set-mute.*DEFAULT_AUDIO_SOURCE/.test(trimmed))
                return action("Toggle mic mute", "Media & devices", detail);
            if (/wpctl\s+set-mute.*DEFAULT_AUDIO_SINK/.test(trimmed))
                return action("Toggle mute", "Media & devices", detail);
            if (/brightnessctl.*5%\+/.test(trimmed))
                return action("Brightness up", "Media & devices", detail);
            if (/brightnessctl.*5%-/.test(trimmed))
                return action("Brightness down", "Media & devices", detail);
            var launch = /uwsm\s+app\s+--\s+([^\s'"]+)/.exec(trimmed);
            if (launch) {
                var app = launch[1].replace(/\.desktop$/, "");
                var names = {
                    "kitty": "Kitty terminal",
                    "brave-browser": "Brave",
                    "code": "VS Code",
                    "nemo": "Files (Nemo)",
                    "waypaper": "Wallpaper picker"
                };
                return action("Launch " + (names[app] || app), "Applications", detail);
            }
            return action("Run command", "Applications", detail);
        }

        function describeAction(name, darg) {
            var argStr = (darg || "").trim();
            var strArg = null;
            var tbl = null;
            if (argStr === "") {
            } else if (argStr[0] === '"' || argStr[0] === "'") {
                strArg = unquote(argStr);
            } else if (argStr[0] === "{") {
                tbl = parseTable(argStr);
            }
            var fixed = {
                "window.close": [ "Close active window", "Windows" ],
                "window.kill": [ "Force-close active window", "Windows" ],
                "window.float": [ "Toggle floating window", "Windows" ],
                "window.fullscreen": [ "Toggle fullscreen", "Windows" ],
                "window.drag": [ "Drag window", "Windows" ],
                "window.resize": [ "Resize window", "Windows" ]
            };
            if (fixed[name] !== undefined)
                return action(fixed[name][0], fixed[name][1]);
            if (name === "layout") {
                var layoutLabels = {
                    "togglesplit": "Toggle split layout"
                };
                return action(layoutLabels[strArg] || (strArg ? "Layout: " + strArg : "Layout"), "Windows", strArg || "");
            }
            if (name === "exec_cmd" || name === "exec_raw")
                return describeCommand(strArg || "");
            if (name === "focus") {
                if (tbl) {
                    if (tbl.direction)
                        return action("Focus " + tbl.direction, "Focus & move");
                    if (tbl.workspace !== undefined) {
                        var ws = String(tbl.workspace);
                        if (ws === "previous")
                            return action("Previous workspace", "Workspaces");
                        if (ws === "+1")
                            return action("Next workspace", "Workspaces");
                        if (ws === "-1")
                            return action("Previous workspace", "Workspaces");
                        return action("Focus workspace " + ws, "Workspaces");
                    }
                }
                return action("Focus", "Focus & move");
            }
            if (name === "window.move" && tbl) {
                if (tbl.direction)
                    return action("Move window " + tbl.direction, "Focus & move");
                if (tbl.workspace !== undefined) {
                    var s = "Move to workspace " + tbl.workspace;
                    if (tbl.follow === "false")
                        s += " (no follow)";
                    return action(s, "Workspaces");
                }
            }
            return action(name.replace(/\./g, " "), "Other");
        }

        var map = {};
        var calls = findCalls(expandLoops(src || ""));
        for (var ci = 0; ci < calls.length; ci++) {
            var args = splitArgs(calls[ci]);
            var keys = evalStringExpr(args[0] || "");
            if (!keys)
                continue;
            var dm = /^hl\.dsp\.([\w.]+)\s*\(([\s\S]*)\)$/.exec((args[1] || "").trim());
            if (!dm)
                continue;
            map[canonicalCombo(keys)] = describeAction(dm[1], dm[2]);
        }
        return map;
    }

    function bindCategory(action) {
        if (!action)
            return "Other";
        if (/workspace/i.test(action))
            return "Workspaces";
        if (/^(Focus|Move window)\b/i.test(action))
            return "Focus & move";
        if (/volume|brightness|mute|track|play|pause/i.test(action))
            return "Media & devices";
        if (/lock|shutdown|session|screenshot/i.test(action))
            return "System";
        if (/window|fullscreen|float|split|layout/i.test(action))
            return "Windows";
        if (/Run|Launch|launcher|wallpaper/i.test(action))
            return "Applications";
        return "Other";
    }

    // MprisPlayer reports position/length in seconds (ms precision)
    function fmtSec(sec) {
        if (!sec || sec <= 0)
            return "0:00";
        var s = Math.floor(sec);
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }

    function calendarCells(d) {
        var cells = [];
        var offset = (new Date(d.getFullYear(), d.getMonth(), 1).getDay() + 6) % 7;
        var dim = new Date(d.getFullYear(), d.getMonth() + 1, 0).getDate();
        var dimPrev = new Date(d.getFullYear(), d.getMonth(), 0).getDate();
        for (var i = 0; i < 42; i++) {
            if (i < offset)
                cells.push({
                    "day": dimPrev - offset + 1 + i,
                    "other": true
                });
            else if (i - offset < dim)
                cells.push({
                    "day": i - offset + 1,
                    "other": false
                });
            else
                cells.push({
                    "day": i - offset - dim + 1,
                    "other": true
                });
        }
        return cells;
    }
}
