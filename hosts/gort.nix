# ThinkPad-specific settings, linked to /etc/nixos/local.nix on that machine
{ ... }:
{
  # Internal keyboard only: swap left Alt and Super
  services.udev.extraHwdb = ''
    evdev:name:AT Translated Set 2 keyboard:dmi:bvn*:bvr*:bd*:svnLENOVO*:pn*
     KEYBOARD_KEY_38=leftmeta
     KEYBOARD_KEY_db=leftalt
  '';
}
