{
  ...
}:
{
  # always on: unbounded journal silently fills the disk
  services.journald = {
    storage = "persistent";
    extraConfig = ''
      SystemMaxUse=1G
    '';
  };
}
