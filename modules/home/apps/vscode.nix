{
  lib,
  cfg,
  pkgs,
  ...
}:
{
  config = lib.mkIf (cfg.desktop.enable && cfg.home.vscode.enable) {
    programs.vscode = {
      enable = true;

      # secrets backend is gnome-keyring (desktop/hyprland.nix)
      argvSettings = {
        "locale" = "pl";
        "enable-crash-reporter" = false;
        "password-store" = "gnome-libsecret";
      };

      profiles.default = {
        userSettings = {
          "update.mode" = "none";
          "update.showReleaseNotes" = false;
          "window.customTitleBarVisibility" = "auto";
          "window.titleBarStyle" = "custom";
          "workbench.activityBar.location" = "top";
          "workbench.sideBar.location" = "right";
          "terminal.integrated.fontFamily" = "JetBrainsMono Nerd Font";
          "telemetry.telemetryLevel" = "off";
          "explorer.confirmDragAndDrop" = false;
          "editor.formatOnSave" = true;
          "editor.formatOnPaste" = true;
          "editor.defaultFormatter" = "esbenp.prettier-vscode";
          "[nix]" = {
            "editor.defaultFormatter" = "jnoortheen.nix-ide";
          };
          "git.confirmSync" = false;
          "git.suggestSmartCommit" = false;
          "diffEditor.maxComputationTime" = 0;
          "diffEditor.hideUnchangedRegions.enabled" = true;
          "editor.unicodeHighlight.ambiguousCharacters" = false;
          "chat.viewSessions.orientation" = "stacked";
          "diffEditor.renderSideBySide" = false;

        };

        extensions = with pkgs.vscode-extensions; [
          esbenp.prettier-vscode
          eamodio.gitlens
          donjayamanne.githistory
          mhutchie.git-graph
          github.vscode-pull-request-github
          jnoortheen.nix-ide
          ms-ceintl.vscode-language-pack-pl
          github.copilot
          github.copilot-chat
        ];
      };
    };
  };
}
