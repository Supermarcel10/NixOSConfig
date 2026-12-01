{ pkgs, paths, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./boot-improvements.nix

    # Hardware Configs
    (paths.hardware + /zen4-cpu.nix)   # AMD P-State, Ryzen scheduling tuning
    (paths.hardware + /amd-gpu.nix)    # AMD GPU overdrive, video drivers
    (paths.hardware + /memory.nix)     # zram swap, memory sysctl tuning
    (paths.hardware + /storage.nix)    # I/O scheduler, dirty page tuning
    (paths.hardware + /audio.nix)      # Audio latency optimization

    (paths.desktop_environments + /hyprland/environment.nix)
    (paths.desktop_environments + /hyprland/quickshell.nix)
    (paths.greeters + /regreet.nix)

    (paths.modules + /configuration.nix)
    (paths.modules + /aliases.nix)
    (paths.modules + /bash.nix)
    (paths.modules + /ssh-knownhosts.nix)
    (paths.modules + /printing.nix)
    (paths.modules + /cross-compilation.nix)
    (paths.modules + /remote-builders.nix)

    (paths.apps + /ollama.nix)
    (paths.apps + /whisper-dictation.nix)

    (paths.profiles + /generic.nix)
    (paths.profiles + /development.nix)
    (paths.profiles + /gaming.nix)
    (paths.profiles + /photography.nix)
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.supportedFilesystems = [ "ntfs" ];

  networking.hostName = "marcel-pc";

  boot.kernelPackages = pkgs.linuxPackages_6_18;

  # NixOS Rebuild Limits
  nix.settings = {
    max-jobs = 4;
    cores = 14;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  # =========
  # TEMPORARY TO BE REMOVED
  # =========
  programs.ssh.askPassword = "";

  # KDE apps kept until Hyprland-native replacements
  environment.systemPackages = with pkgs; [
    kdePackages.ark # Archives/Extraction
    kdePackages.gwenview # Images
    kdePackages.okular # PDFs
    kdePackages.ktexteditor # KATE text editor
  ];

  # =========
  # END REMOVAL
  # =========

  # Configure console keymap
  console.keyMap = "pl2";

  # Group Setup
  users.groups.secret-manager = { };

  # User Account Setup
  users.users.marcel = {
    isNormalUser = true;
    description = "Marcel";
    extraGroups = [
      "networkmanager"
      "secret-manager"
      "wheel"
    ];
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  # Set up /etc/nixos/secrets/ directory permissions
  systemd.tmpfiles.rules = [
    "z /etc/nixos/secrets/** 0775 root secret-manager -"
  ];

  # DO NOT CHANGE STATE WITHOUT READING DOCS!
  system.stateVersion = "24.11";
}
