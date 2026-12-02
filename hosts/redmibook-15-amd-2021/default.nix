{ pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
    ./acpi.nix
  ];
  networking = {
    hostName = "redmibook-15-amd-2021";
    networkmanager.enable = false;
    useDHCP = false;
    useNetworkd = true;
    wireless.iwd = {
      enable = true;
      settings = {
        General.EnableNetworkConfiguration = true;
        Network.EnableIPv6 = true;
      };
    };
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8 * 1024;
    }
  ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  services = {
    tuned.enable = true;
    resolved.enable = true;
    # usbmuxd.enable = true; # uncomment only for iPhone tethering
  };
  systemd.network.wait-online.enable = false;
  systemd.network.networks."20-wired" = {
    matchConfig.Name = "en* eth* usb*";
    networkConfig.DHCP = "yes";
    dhcpV4Config.RouteMetric = 100;
    linkConfig.RequiredForOnline = "no";
  };

  boot = {
    blacklistedKernelModules = [ "i2c_piix4" ];
    kernelParams = [
      "systemd.log_level=debug"
      "udev.log_level=debug"
    ];
    loader = {
      systemd-boot.enable = false;
      grub.enable = false;
      efi.canTouchEfiVariables = false;
      external = {
        enable = true;
        installHook = pkgs.writeShellScript "refine-hook" ''
          				set -eu
          				export PATH=${pkgs.coreutils}/bin:$PATH
          				toplevel="$1"
          				install -D -m 0644 "$toplevel/kernel" /boot/bzImage.new
          				install -D -m 0644 "$toplevel/initrd" /boot/initrd.new
          				mv -f /boot/bzImage.new /boot/bzImage
          				mv -f /boot/initrd.new /boot/initrd
          				printf '"NixOS" "init=%s/init %s initrd=\\boot\\initrd"\n' "$toplevel" "$(cat "$toplevel/kernel-params")" > /boot/refind_linux.conf
          				'';
      };
    };
  };

  age = {
    identityPaths = [ "/home/zxvfc/.ssh/id_ed25519" ];
    secrets.ssh_hosts = {
      file = ../../secrets/ssh_hosts.age;
      owner = "zxvfc";
      mode = "0400";
    };
  };

  environment.systemPackages = [
    pkgs.bluetui
    pkgs.impala
    pkgs.cloudflared
  ];

  system.stateVersion = "26.11";
}
