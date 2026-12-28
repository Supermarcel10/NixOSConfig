{ pkgs, lib, unstable, inputs, ... }:

let
  wd-pkg = inputs.whisper-dictation.packages.${pkgs.stdenv.hostPlatform.system}.whisper-dictation-vulkan;

  # Workaround to upstream packaging issue.inherit
  # Tracked upstream as jacopone/whisper-dictation#6, with the same fix in
  # PR #7 (https://github.com/jacopone/whisper-dictation/pull/7). 
  gi-typelib-path = lib.makeSearchPath "lib/girepository-1.0" (with unstable; [
    gobject-introspection
    gtk4
    graphene
    pango.out
    gdk-pixbuf
    harfbuzz
    glib.out
  ]);

  whisperModelName = "base";
  whisperModel = pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-${whisperModelName}.bin";
    hash = "sha256-YO1bw90U7qhWST0zQ0m0BXgt3K8AKNS130CINF+6Lv4=";
  };

  defaultConfig = ''
    hotkey:
      modifiers:
        - super
      key: period

    input_device: null

    whisper:
      model: ${whisperModelName}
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
      GI_TYPELIB_PATH = gi-typelib-path;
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

    modelDir="$HOME/.local/share/whisper/models"
    mkdir -p "$modelDir"
    ln -sfn ${whisperModel} "$modelDir/ggml-${whisperModelName}.bin"
  '';
}
