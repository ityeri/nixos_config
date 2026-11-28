# it this configuration file to define what should be installed on;
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  pkgs,
  config,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-config.nix
    ./kime-ld-patch.nix
  ];

  programs.droidcam.enable = true;

  # Both of udisks2 and polkit is a service for allow general users to addressing actual disks
  # e.g. usage: rpi imager
  services.udisks2.enable = true;
  security.polkit.enable = true;

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    useOSProber = true;
    device = "nodev";
  };

  # You can run ARM64 linux programs directly with this option
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  # Using QEMU with static link ver.
  # This option makes qemu itself includes all dynamic libraries
  boot.binfmt.preferStaticEmulators = true;

  # With this option, grub can automatically adds detected booting elements like "Linux Boot Manager"
  boot.loader.efi.canTouchEfiVariables = true;
  # dvb_usb_rtl28xxu module binds SDR devices as a TV driver by default
  # To using SDR in softwares like sdrpp, we need to disable it
  boot.blacklistedKernelModules = [ "dvb_usb_rtl28xxu" ];

  boot.tmp.useTmpfs = true; # For /tmp/

  # Avahi is a automatic local device or service DSN finder
  # Im using it for my printer
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Home epson printer setting
  services.printing = {
    enable = true;
    drivers = [ pkgs.epson-escpr ];
  };

  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        # Run QEMU as root, often necessary for bridged networking/GPU passthrough
        runAsRoot = true;
        # Enables TPM for Windows 11 compatibility
        swtpm.enable = true;
      };
    };

    podman.enable = true;

    # `podman machine start` needs gvproxy for host<->VM networking, but it's
    # not bundled with podman on NixOS, so point containers.conf at it.
    # Also re-add podman's own libexec dir (netavark/aardvark-dns live there)
    # since setting this option replaces the default search list entirely.
    containers.containersConf.settings.engine.helper_binaries_dir = [
      "${pkgs.gvproxy}/bin"
      "${config.virtualisation.podman.package}/libexec/podman"
    ];

    # Required for short name image pulling (e.g. `redis:latest`)
    # In default, nixos blocks all short name pulling fron unqualified oci provider
    # (probably)
    containers.registries.settings.unqualified-search-registries = [ "docker.io" ];
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    libx11
    libxcursor
    libxi
    libxrandr
  ];

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };
  services.udev.packages = [ pkgs.rtl-sdr ];

  home-manager.backupFileExtension = "overwrite";

  fonts.packages = with pkgs; [
    nerd-fonts.monaspace
    nanum
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
    ];
    config.common.default = "gtk";
  };

  xdg.mime = {
    # TODO I want to change a default image viewer...
    enable = true;
    defaultApplications = {
      "inode/directory" = [ "asdf" ];
      "x-scheme-handler/file" = [ "asdf" ];
    };
  };

  # Network settings
  networking.networkmanager.enable = true;
  networking.nameservers = [
    "1.1.1.1"
    "8.8.8.8"
  ];
  networking.hostName = "it";
  networking.networkmanager.dns = "none";
  networking.interfaces.enp3s0.wakeOnLan = {
    enable = true;
    policy = [ "magic" ];
  };

  # Set your time zone.
  time.timeZone = "Asia/Seoul";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ko_KR.UTF-8";
    LC_IDENTIFICATION = "ko_KR.UTF-8";
    LC_MEASUREMENT = "ko_KR.UTF-8";
    LC_MONETARY = "ko_KR.UTF-8";
    LC_NAME = "ko_KR.UTF-8";
    LC_NUMERIC = "ko_KR.UTF-8";
    LC_PAPER = "ko_KR.UTF-8";
    LC_TELEPHONE = "ko_KR.UTF-8";
    LC_TIME = "ko_KR.UTF-8";
  };

  i18n.inputMethod = {
    type = "kime";
    enable = true;
  };

  # Desktop environment
  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = false;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.opentabletdriver.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.it = {
    isNormalUser = true;
    description = "it";
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
      "uinput"
      "disk"
    ];
    packages = with pkgs; [ ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # rust-analyzer (mason) needs rust std sources and rustc in nixpkgs ships no rust-src
  environment.sessionVariables = {
    RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim
    wget
    neovim
    git
    xdg-utils
    glib
  ];

  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
  ];

  networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
