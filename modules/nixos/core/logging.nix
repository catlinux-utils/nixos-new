{
  ...
}:
{
  # always on: unbounded journal silently fills the disk
  services.journald.settings.Journal = {
    Storage = "persistent";
    SystemMaxUse = "1G";
  };
}
