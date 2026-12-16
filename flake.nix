{
  description = "A CHIP-8 (1977 COSMAC VIP instruction set) interpreter for the terminal.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    chip-8-database = {
      url = "github:chip-8/chip-8-database/4b2a2a33f3392d813e8be4c7b955838d0797b425";
      flake = false;
    };

    cl-nix-forge = {
      url = "github:nerima-lisp/cl-nix-forge/v0.8.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.orgsite.follows = "orgsite";
    };

    orgsite = {
      url = "github:nerima-lisp/orgsite/v0.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cl-tty-kit = {
      url = "github:nerima-lisp/cl-tty-kit/v1.10.0";
      flake = false;
    };

    cl-cli = {
      url = "github:nerima-lisp/cl-cli/v1.5.0";
      flake = false;
    };

    cl-concurrent-kit = {
      url = "github:nerima-lisp/cl-concurrent-kit/v0.8.0";
      flake = false;
    };

    cl-audio-kit = {
      url = "github:nerima-lisp/cl-audio-kit/v0.1.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cl-crypto-kit = {
      url = "github:nerima-lisp/cl-crypto-kit/v0.2.1";
      flake = false;
    };

    cl-boundary-kit = {
      url = "github:nerima-lisp/cl-boundary-kit/v2.3.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.cl-weave.follows = "cl-weave";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };

    cl-date-kit = {
      url = "github:nerima-lisp/cl-date-kit/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };

    cl-codec-kit = {
      url = "github:nerima-lisp/cl-codec-kit/v0.6.0";
      flake = false;
    };

    cl-host-kit = {
      url = "github:nerima-lisp/cl-host-kit/v0.3.1";
      flake = false;
    };

    cl-json-kit = {
      url = "github:nerima-lisp/cl-json-kit/v1.2.0";
      flake = false;
    };

    cl-weave = {
      url = "github:nerima-lisp/cl-weave/v1.7.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.paredit-cli.follows = "paredit-cli";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };

    paredit-cli = {
      url = "github:nerima-lisp/paredit-cli/v1.7.5";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    cl-parser-kit = {
      url = "github:nerima-lisp/cl-parser-kit/v1.1.1";
      flake = false;
    };

    cl-log-kit = {
      url = "github:nerima-lisp/cl-log-kit/v2.2.0";
      flake = false;
    };

    cl-toml-kit = {
      url = "github:nerima-lisp/cl-toml-kit/v0.3.0";
      flake = false;
    };

    cl-observability-kit = {
      url = "github:nerima-lisp/cl-observability-kit/v1.0.0";
      flake = false;
    };

    cl-prolog-kit = {
      url = "github:nerima-lisp/cl-prolog-kit/v1.7.0";
      flake = false;
    };

    cl-dataflow-kit = {
      url = "github:nerima-lisp/cl-dataflow-kit/v1.2.0";
      flake = false;
    };

    timendus-chip8-test-suite = {
      url = "github:Timendus/chip8-test-suite/v4.2";
      flake = false;
    };

    chip8archive = {
      url = "github:JohnEarnest/chip8Archive/761e3ffc63f43e6a849e80714122feff2afca208";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      cl-nix-forge,
      orgsite,
      cl-tty-kit,
      cl-cli,
      cl-concurrent-kit,
      cl-audio-kit,
      cl-crypto-kit,
      cl-boundary-kit,
      cl-date-kit,
      cl-codec-kit,
      cl-host-kit,
      cl-json-kit,
      cl-weave,
      paredit-cli,
      treefmt-nix,
      cl-parser-kit,
      cl-log-kit,
      cl-toml-kit,
      cl-observability-kit,
      cl-dataflow-kit,
      cl-prolog-kit,
      chip-8-database,
      timendus-chip8-test-suite,
      chip8archive,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      flakeLock = builtins.fromJSON (builtins.readFile ./flake.lock);
      databaseRevision = flakeLock.nodes."chip-8-database".locked.rev;
    in
    cl-nix-forge.lib.${builtins.head systems}.mkPackageFlake {
      inherit self systems nixpkgs;

      pname = "cl-chip8";

      asd = ./cl-chip8.asd;

      root = ./.;

      sourceInclude = [
        ./t/timendus.snapshots
        ./t/chip8archive.snapshots
      ];

      meta = {
        description = "A CHIP-8 (1977 COSMAC VIP instruction set) interpreter for the terminal.";
        homepage = "https://github.com/nerima-lisp/cl-chip8";
        license = nixpkgs.lib.licenses.mit;
        platforms = nixpkgs.lib.platforms.unix;
      };

      lispDependencies =
        ctx:
        let
          codecKit = ctx.cl.lispDerivation {
            pname = "cl-codec-kit";
            version = ctx.cl.fromAsdSystem "${cl-codec-kit}/cl-codec-kit.asd";
            src = cl-codec-kit;
            lispSystem = "cl-codec-kit";
          };
          hostKit = ctx.cl.lispDerivation {
            pname = "cl-host-kit";
            version = ctx.cl.fromAsdSystem "${cl-host-kit}/cl-host-kit.asd";
            src = cl-host-kit;
            lispSystem = "cl-host-kit";
          };
          jsonKit = ctx.cl.lispDerivation {
            pname = "cl-json-kit";
            version = ctx.cl.fromAsdSystem "${cl-json-kit}/cl-json-kit.asd";
            src = cl-json-kit;
            lispSystem = "cl-json-kit";
          };
          cryptoKit = ctx.cl.lispDerivation {
            pname = "cl-crypto-kit";
            version = ctx.cl.fromAsdSystem "${cl-crypto-kit}/cl-crypto-kit.asd";
            src = cl-crypto-kit;
            lispSystem = "cl-crypto-kit";
          };
          boundaryKit = ctx.cl.lispDerivation {
            pname = "cl-boundary-kit";
            version = ctx.cl.fromAsdSystem "${cl-boundary-kit}/cl-boundary-kit.asd";
            src = cl-boundary-kit;
            lispSystem = "cl-boundary-kit";
            lispDependencies = [ hostKit ];
          };
          dateKit = ctx.cl.lispDerivation {
            pname = "cl-date-kit";
            version = ctx.cl.fromAsdSystem "${cl-date-kit}/cl-date-kit.asd";
            src = cl-date-kit;
            lispSystem = "cl-date-kit";
          };
          concurrentKit = ctx.cl.lispDerivation {
            pname = "cl-concurrent-kit";
            version = ctx.cl.fromAsdSystem "${cl-concurrent-kit}/cl-concurrent-kit.asd";
            src = cl-concurrent-kit;
            lispSystem = "cl-concurrent-kit";
            lispDependencies = [
              boundaryKit
              dateKit
            ];
          };
          parserKit = ctx.cl.lispDerivation {
            pname = "cl-parser-kit";
            version = ctx.cl.fromAsdSystem "${cl-parser-kit}/cl-parser-kit.asd";
            src = cl-parser-kit;
            lispSystem = "cl-parser-kit";
          };
          logKit = ctx.cl.lispDerivation {
            pname = "cl-log-kit";
            version = ctx.cl.fromAsdSystem "${cl-log-kit}/cl-log-kit.asd";
            src = cl-log-kit;
            lispSystem = "cl-log-kit";
            lispDependencies = [
              dateKit
              concurrentKit
              hostKit
            ];
          };
          tomlKit = ctx.cl.lispDerivation {
            pname = "cl-toml-kit";
            version = ctx.cl.fromAsdSystem "${cl-toml-kit}/cl-toml-kit.asd";
            src = cl-toml-kit;
            lispSystem = "cl-toml-kit";
            lispDependencies = [
              codecKit
              parserKit
              dateKit
            ];
          };
          observabilityKit = ctx.cl.lispDerivation {
            pname = "cl-observability-kit";
            version = ctx.cl.fromAsdSystem "${cl-observability-kit}/cl-observability-kit.asd";
            src = cl-observability-kit;
            lispSystem = "cl-observability-kit";
            lispDependencies = [
              concurrentKit
              boundaryKit
            ];
          };
          prologKit = ctx.cl.lispDerivation {
            pname = "cl-prolog-kit";
            version = ctx.cl.fromAsdSystem "${cl-prolog-kit}/cl-prolog-kit.asd";
            src = cl-prolog-kit;
            lispSystem = "cl-prolog-kit";
          };
          dataflowKit = ctx.cl.lispDerivation {
            pname = "cl-dataflow-kit";
            version = ctx.cl.fromAsdSystem "${cl-dataflow-kit}/cl-dataflow-kit.asd";
            src = cl-dataflow-kit;
            lispSystem = "cl-dataflow-kit";
            lispDependencies = [
              prologKit
              concurrentKit
            ];
          };
        in
        [
          prologKit
          dataflowKit
          (ctx.cl.lispDerivation {
            pname = "cl-tty-kit";
            version = ctx.cl.fromAsdSystem "${cl-tty-kit}/cl-tty-kit.asd";
            src = cl-tty-kit;
            lispSystem = "cl-tty-kit";
            lispDependencies = [
              codecKit
              concurrentKit
            ];
          })
          (ctx.cl.lispDerivation {
            pname = "cl-cli";
            version = ctx.cl.fromAsdSystem "${cl-cli}/cl-cli.asd";
            src = cl-cli;
            lispSystem = "cl-cli";
            lispDependencies = [ hostKit ];
          })
          dateKit
          concurrentKit
          cl-audio-kit.packages.${ctx.system}.cl-audio-kit
          cryptoKit
          hostKit
          jsonKit
          logKit
          tomlKit
          observabilityKit
          parserKit
        ];

      lispCheckDependencies = ctx: [
        (ctx.cl.lispDerivation {
          pname = "cl-weave";
          version = ctx.cl.fromAsdSystem "${cl-weave}/cl-weave.asd";
          src = cl-weave;
          lispSystem = "cl-weave";
        })
      ];

      executable = {
        installSource = true;
        programPath = "src/cl-chip8";
      };

      timeoutSeconds = 600;
      killAfterSeconds = 30;

      docs.root = ./docs;
      docs.orgsite = orgsite;

      treefmt.evalModule = treefmt-nix.lib.evalModule;

      extraOutputs = ctx: {
        packages.timendus = ctx.pkgs.runCommand "timendus-chip8-test-suite" { } ''
          cp -r ${timendus-chip8-test-suite} "$out"
        '';
        packages.chip8archive = ctx.pkgs.runCommand "chip8archive" { } ''
          cp -r ${chip8archive} "$out"
        '';
        checks = {
          paredit-lint =
            ctx.pkgs.runCommand "cl-chip8-paredit-lint"
              {
                nativeBuildInputs = [
                  paredit-cli.packages.${ctx.system}.default
                  ctx.pkgs.jq
                ];
              }
              ''
                set -o pipefail
                paredit inspect workspace --output json "${ctx.src}" | jq -r '
                  . as $report
                  | (
                      [
                        $report.files[]
                        | select(.status == "parse-error")
                        | "\(.path): \(.error)"
                      ]
                      + ["paredit-lint: \($report.parsed_count) file(s) parsed, \($report.parse_error_count) parse error(s)"]
                    )[],
                    (if $report.parse_error_count == 0 then empty else error("parse errors found") end)
                '
                touch "$out"
              '';

          build = ctx.executable;
        };
      };

      overrideOutputs =
        ctx:
        let
          portaudioLibrary = "${ctx.pkgs.portaudio}/lib/${
            if ctx.pkgs.stdenv.hostPlatform.isDarwin then "libportaudio.dylib" else "libportaudio.so"
          }";
          audioLauncher =
            ctx.pkgs.runCommand "cl-chip8-audio-launcher"
              {
                nativeBuildInputs = [ ctx.pkgs.makeWrapper ];
                meta.mainProgram = "cl-chip8";
                meta.description = "Run cl-chip8 with its Nix PortAudio library available.";
              }
              ''
                mkdir -p "$out/bin"
                makeWrapper "${ctx.executable}/bin/cl-chip8" "$out/bin/cl-chip8" \
                  --set-default CL_AUDIO_KIT_PORTAUDIO_LIBRARY "${portaudioLibrary}"
              '';
          audioApp = ctx.cl.mkApp { drv = audioLauncher; };
        in
        {
          apps = {
            default = audioApp;
            cl-chip8 = audioApp;
            test = {
              type = "app";
              program = toString (
                ctx.pkgs.writeShellScript "cl-chip8-test" (''
                  export CHIP8_TIMENDUS_DIR=${timendus-chip8-test-suite}/bin
                  export CL_CHIP8_ROM_CORPUS=${chip8archive}
                  exec ${ctx.generated.apps.test.program} "$@"
                '')
              );
            };
          };

          checks.default = ctx.generated.checks.default.overrideAttrs (old: {
            preCheck = (old.preCheck or "") + ''
              export CHIP8_TIMENDUS_DIR=${timendus-chip8-test-suite}/bin
              export CL_CHIP8_ROM_CORPUS=${chip8archive}
              rom_db_generated="$(mktemp)"
              trap 'rm -f "$rom_db_generated"' EXIT
              sbcl --script tools/generate-rom-database.lisp \
                --input-dir "${chip-8-database}" \
                --output "$rom_db_generated" \
                --source-revision "${databaseRevision}"
              cmp "$rom_db_generated" src/rom-database-data.lisp
            '';
          });
        };
    };
}
