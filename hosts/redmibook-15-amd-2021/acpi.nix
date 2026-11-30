{ pkgs, ... }:
let
  acpiOverride =
    pkgs.runCommand "acpi_override.img"
      {
        nativeBuildInputs = [
          pkgs.acpica-tools
          pkgs.cpio
        ];
      }
      ''
        mkdir -p kernel/firmware/acpi
        iasl -p kernel/firmware/acpi/dsdt ${./dsdt.dsl}
        find kernel | cpio -H newc --create > $out
      '';
in
{
  boot.initrd.prepend = [ "${acpiOverride}" ];
}
