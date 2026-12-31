# Memtest86+ as a boot menu entry. ESP is mounted at /efi.
{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.cfg.boot.memtest = {
    enable = lib.mkEnableOption "Memtest86+ boot menu entry";
  };

  config = lib.mkIf config.cfg.boot.memtest.enable {
    # plain systemd-boot loader: upstream module copies the EFI app and adds the
    # entry (inert under lanzaboote, which force-disables the systemd-boot module)
    boot.loader.systemd-boot.memtest86.enable = lib.mkIf (!config.boot.lanzaboote.enable) true;

    # lanzaboote only installs UKIs — install the EFI app and its systemd-boot
    # entry ourselves (Secure Boot needs the binary signed with the sbctl key)
    system.activationScripts.memtest86plus = lib.mkIf config.boot.lanzaboote.enable {
      text = ''
        install -Dm0444 ${pkgs.memtest86plus.efi} /efi/EFI/memtest86/mt86plus.efi
        cat > /efi/loader/entries/memtest86plus.conf <<'EOF'
        title  Memtest86+
        efi    /EFI/memtest86/mt86plus.efi
        sort-key z_memtest86plus
        EOF
      ''
      + lib.optionalString config.cfg.boot.secureBoot.enable ''
        if [ -e /var/lib/sbctl/keys/db/db.pem ]; then
          ${pkgs.sbctl}/bin/sbctl sign -s /efi/EFI/memtest86/mt86plus.efi >/dev/null 2>&1 || true
        fi
      '';
    };
  };
}
