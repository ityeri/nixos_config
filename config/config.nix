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

  fileSystems = {
    "/asdf" = {
      device = "/dev/disk/by-uuid/bb51c29b-a92a-4cd9-9f65-780bda270aa8";
      fsType = "ext4";
    };
  };

  programs = {
    droidcam.enable = true;

    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        libx11
        libxcursor
        libxi
        libxrandr
      ];
    };

    # Some very convenient program
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    # Desktop environment
    hyprland = {
      enable = true;
      withUWSM = true;
    };
  };

  services = {
    # Both of udisks2 and polkit is a service for allow general users to addressing actual disks
    # e.g. usage: rpi imager
    udisks2.enable = true;

    # Avahi is a automatic local device or service DSN finder
    # Im using it for my printer
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    # Home epson printer setting
    printing = {
      enable = true;
      drivers = [ pkgs.epson-escpr ];
    };

    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = true;
      };
      ports = [ 2222 ];
    };

    udev.packages = [ pkgs.rtl-sdr ];

    xserver = {
      # Configure keymap in X11
      xkb = {
        layout = "us";
        variant = "";
      };

      videoDrivers = [ "nvidia" ];
    };
  };

  security.polkit.enable = true;

  boot = {
    loader = {
      grub = {
        enable = true;
        efiSupport = true;
        useOSProber = true;
        device = "nodev";
      };

      # With this option, grub can automatically adds detected booting elements like "Linux Boot Manager"
      efi.canTouchEfiVariables = true;
    };

    binfmt = {
      # You can run ARM64 linux programs directly with this option
      emulatedSystems = [ "aarch64-linux" ];
      # Using QEMU with static link ver.
      # This option makes qemu itself includes all dynamic libraries
      preferStaticEmulators = true;
    };

    # dvb_usb_rtl28xxu module binds SDR devices as a TV driver by default
    # To using SDR in softwares like sdrpp, we need to disable it
    blacklistedKernelModules = [ "dvb_usb_rtl28xxu" ];

    tmp.useTmpfs = true; # For /tmp/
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

    containers = {
      # `podman machine start` needs gvproxy for host<->VM networking, but it's
      # not bundled with podman on NixOS, so point containers.conf at it.
      # Also re-add podman's own libexec dir (netavark/aardvark-dns live there)
      # since setting this option replaces the default search list entirely.
      containersConf.settings.engine.helper_binaries_dir = [
        "${pkgs.gvproxy}/bin"
        "${config.virtualisation.podman.package}/libexec/podman"
      ];

      # Required for short name image pulling (e.g. `redis:latest`)
      # In default, nixos blocks all short name pulling fron unqualified oci provider
      # (probably)
      registries.settings.unqualified-search-registries = [ "docker.io" ];
    };
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Shell setting file backup (like `.bashrc`)
  home-manager.backupFileExtension = "overwrite";

  fonts.packages = with pkgs; [
    nerd-fonts.monaspace
    nanum
  ];

  xdg = {
    portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
        xdg-desktop-portal-hyprland
      ];
      config.common.default = "gtk";
    };
    mime = {
      # TODO I want to change a default image viewer...
      enable = true;
      defaultApplications = {
        "inode/directory" = [ "asdf" ];
        "x-scheme-handler/file" = [ "asdf" ];
      };
    };

  };

  # Network settings
  networking = {
    networkmanager = {
      enable = true;
      dns = "none";
    };
    nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];
    hostName = "it";
    firewall.enable = false;

    interfaces.enp3s0.wakeOnLan = {
      enable = true;
      policy = [ "magic" ];
    };
  };

  # Set your time zone.
  time.timeZone = "Asia/Seoul";

  i18n = {
    # Select internationalisation properties.
    defaultLocale = "en_US.UTF-8";

    extraLocaleSettings = {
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

    inputMethod = {
      type = "kime";
      enable = true;
    };
  };

  hardware = {
    nvidia.open = false;

    graphics = {
      enable = true;
      enable32Bit = true;
    };

    opentabletdriver.enable = true;
  };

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

  systemd.tmpfiles.rules = [
    "d /data 0755 it users -"
  ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  environment = {
    # rust-analyzer (mason) needs rust std sources and rustc in nixpkgs ships no rust-src
    sessionVariables = {
      RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
    };

    # List packages installed in system profile. To search, run:
    # $ nix search wget
    systemPackages = with pkgs; [
      vim
      wget
      neovim
      git
      xdg-utils
      glib
    ];

    pathsToLink = [
      "/share/applications"
      "/share/xdg-desktop-portal"
    ];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
