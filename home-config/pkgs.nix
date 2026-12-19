# Theas packages are managed by home-manager and installed in userspace

{ pkgs, ... }:

with pkgs;
[
  # cli tools
  gnumake
  _7zz
  claude-code
  k9s
  tree
  vagrant
  git
  gh
  htop-vim
  fastfetch
  tmux
  pulseaudio
  detach
  platformio
  ffmpeg
  unzip
  qemu
  net-tools
  podman-compose
  ripgrep # Dependency of telescope nvim plugin
  btop

  # language support
  nodejs
  clang
  jdk21_headless
  uv
  rustup # includes cargo, rustc, rustfmt
  python314

  # de
  hyprpaper
  hyprcursor

  # gui apps
  mindustry
  figma-linux
  gource
  freecad
  appimage-run
  lens
  discord
  libreoffice
  qpwgraph
  tetrio-desktop
  ulauncher
  firefox
  vesktop
  krita
  nautilus
  pavucontrol
  prismlauncher
  steam
  gnome-sound-recorder
  sdrpp
  vlc
  gimp
  # for screenshot
  grim
  wl-clipboard-rs
  slurp
  qimgv

  obs-studio
  audacity
  kdePackages.kdenlive

  # ides
  jetbrains.idea
  jetbrains.pycharm
  jetbrains.webstorm
  vscode

  arduino-ide

  # others
  wine
  opentabletdriver
  easyeffects
  virtiofsd
]
