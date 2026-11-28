{
  username,
  pkgs,
  ...
}:

{
  imports = [
    ./alacritty.nix
  ];

  home = {
    username = username;
    homeDirectory = "/home/${username}";

    packages = import ./pkgs.nix { inherit pkgs; };

    #
    stateVersion = "25.05";
  };

  xresources.properties = {
    "Xcursor.size" = 16;
    "Xft.dpi" = 172;
  };

  programs.direnv.nix-direnv.enable = true;

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  gtk = {
    enable = true;
    gtk4 = {
      theme = {
        name = "Adwaita-dark";
        package = pkgs.gnome-themes-extra;
      };
      extraConfig = {
        gtk-application-prefer-dark-theme = 1;
      };
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  qt = {
    enable = true;
    platformTheme = {
      name = "adwaita";
    };
    style.name = "adwaita-dark";
  };

  xdg = {
    configFile."hypr/.luarc.json".text = builtins.toJSON {
      workspace.library = [ "${pkgs.hyprland}/share/hypr/stubs" ];
      diagnostics.globals = [ "hl" ];
    };

    userDirs = {
      enable = true;
      createDirectories = true;
      setSessionVariables = true;

      desktop = null;
      documents = "/home/${username}/de/docs";
      download = "/home/${username}/down";
      music = null;
      pictures = null;
      publicShare = null;
      templates = null;
      videos = null;
    };

    mimeApps = {
      enable = true;
      defaultApplications = {
        "inode/directory" = [ "nautilus" ];
        "image/jpeg" = [ "qimgv.desktop" ];
        "image/png" = [ "qimgv.desktop" ];
        "image/gif" = [ "qimgv.desktop" ];
        "image/webp" = [ "qimgv.desktop" ];
      };
    };
  };
}
