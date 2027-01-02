{
  lib,
  cfg,
  ...
}:
{
  config = lib.mkIf (cfg.desktop.enable && cfg.home.brave.enable) {
    programs.brave = {
      enable = true;
      commandLineArgs = [
        "--password-store=gnome-libsecret"
        "--enable-accelerated-video-decode"
        "--disable-features=WaylandWpColorManagerV1"
        "--enable-features=MiddleClickAutoscroll,VaapiVideoDecoder,VaapiIgnoreDriverChecks,Vulkan,DefaultANGLEVulkan,VulkanFromANGLE"
      ];
    };

    # one writer per key (xdg.nix owns text/*)
    xdg.mimeApps.defaultApplications = {
      "text/html" = "brave-browser.desktop";
      "x-scheme-handler/http" = "brave-browser.desktop";
      "x-scheme-handler/https" = "brave-browser.desktop";
      "x-scheme-handler/about" = "brave-browser.desktop";
      "x-scheme-handler/unknown" = "brave-browser.desktop";
    };
  };
}
