{ pkgs, ... }:

let
  micName = "alsa_input.usb-HP__Inc_HyperX_SoloCast-00.analog-stereo";

  filterArgs = {
    "node.description" = "Filtered Mic";
    "media.name" = "Filtered Mic";

    "filter.graph" = {
      nodes = [
        # filter: high-pass, 150 Hz
        {
          type = "builtin";
          name = "hpf";
          label = "bq_highpass";
          control = { Freq = 150.0; Q = 0.707; };
        }

        # gain: +10 dB
        # 2.0 = +6 dB, 4.0 = +12 dB.
        {
          type = "builtin";
          name = "gain";
          label = "linear";
          control = { Mult = 3.16; Add = 0.0; };
        }

        # deepfilternet
        {
          type = "ladspa";
          name = "df";
          plugin = "${pkgs.deepfilternet}/lib/ladspa/libdeep_filter_ladspa.so";
          label = "deep_filter_mono";
          control = { "Attenuation Limit (dB)" = 100.0; };
        }

        # gate: threshold -40 dB, reduction -45 dB
        {
          type = "lv2";
          name = "gate";
          plugin = "http://lsp-plug.in/plugins/lv2/gate_mono";
          control = {
            gt = 0.01;
            gr = 0.0056;
            gz = 0.5012;
            at = 8.0;
            rt = 200.0;
            scm = 0;
            scr = 10.0;
          };
        }

        # compressor: threshold -18 dB, makeup +2 dB
        {
          type = "lv2";
          name = "comp";
          plugin = "http://lsp-plug.in/plugins/lv2/compressor_mono";
          control = {
            cm = 0;
            al = 0.1259;
            at = 20.0;
            rt = 100.0;
            cr = 4.0;
            kn = 0.5012;
            mk = 1.2589;
          };
        }
      ];

      links = [
        { output = "hpf:Out"; input = "gain:In"; }
        { output = "gain:Out"; input = "df:Audio In"; }
        { output = "df:Audio Out"; input = "gate:in"; }
        { output = "gate:out"; input = "comp:in"; }
      ];

      inputs = [ "hpf:In" ];
      outputs = [ "comp:out" ];
    };

    "capture.props" = {
      "node.name" = "capture.mic_filtered";
      "node.passive" = true;
      "node.latency" = "960/48000";
      "node.dont-fallback" = true;
      "audio.rate" = 48000;
      "audio.channels" = 1;
      "audio.position" = [ "MONO" ];
      "target.object" = micName;
    };

    "playback.props" = {
      "node.name" = "mic_filtered";
      "node.latency" = "960/48000";
      "media.class" = "Audio/Source";
      "audio.rate" = 48000;
      "audio.channels" = 1;
      "audio.position" = [ "MONO" ];
    };
  };

  filterConf = pkgs.writeText "mic-filter.conf" (builtins.toJSON {
    "context.properties" = { };
    "context.spa-libs" = {
      "audio.convert.*" = "audioconvert/libspa-audioconvert";
      "support.*" = "support/libspa-support";
    };
    "context.modules" = [
      { name = "libpipewire-module-rt"; args = { }; flags = [ "ifexists" "nofail" ]; }
      { name = "libpipewire-module-protocol-native"; }
      { name = "libpipewire-module-client-node"; }
      { name = "libpipewire-module-adapter"; }
      { name = "libpipewire-module-filter-chain"; args = filterArgs; }
    ];
  });
in
{
  systemd.user.services.mic-filter = {
    description = "Filtered mic chain";
    after = [ "pipewire.service" ];
    wants = [ "pipewire.service" ];
    environment.LV2_PATH = "${pkgs.lsp-plugins}/lib/lv2";
    serviceConfig = {
      ExecStart = "${pkgs.pipewire}/bin/pipewire -c ${filterConf}";
      Restart = "no";
    };
  };
}
