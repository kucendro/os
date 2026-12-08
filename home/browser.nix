{ ... }:
{
  programs.chromium = {
    enable = true;
    commandLineArgs = [
      "--hide-crash-restore-bubble"
      "--restore-last-session"
    ];
  };
}
