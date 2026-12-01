{ pkgs, inputs, ... }:

let
  wd-pkg = inputs.whisper-dictation.packages.${pkgs.stdenv.hostPlatform.system}.whisper-dictation-vulkan;

  defaultConfig = ''
    hotkey:
      modifiers:
        - super
      key: period

    input_device: null

    whisper:
      model: base
      language: en
      threads: 4
      use_gpu: true

    ui:
      show_waveform: false
      theme: dark

    processing:
      remove_filler_words: true
      auto_capitalize: true
      auto_punctuate: true

    typing:
      key_delay: 0
      key_hold: 0
      start_delay: 0.3
  '';
in
{
  programs.ydotool.enable = true;

  users.users.marcel.extraGroups = [ "input" "ydotool" ];

  environment.systemPackages = [
    wd-pkg
    pkgs.whisper-cpp-vulkan
  ];

  systemd.user.services.whisper-dictation = {
    enable = true;
    description = "Whisper Dictation - local speech-to-text daemon";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${wd-pkg}/bin/whisper-dictation";
      Restart = "on-failure";
      RestartSec = "5";
    };
    environment = {
      PYTHONUNBUFFERED = "1";
    };
  };

  # Seed ~/.config/whisper-dictation/config.yaml once
  system.userActivationScripts.whisper-dictation.text = ''
    cfg="$HOME/.config/whisper-dictation/config.yaml"
    if [ ! -f "$cfg" ]; then
      mkdir -p "$(dirname "$cfg")"
      cat > "$cfg" <<'EOF'
    ${defaultConfig}EOF
    fi
  '';
}
