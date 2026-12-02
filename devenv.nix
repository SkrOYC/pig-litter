{ pkgs, inputs, ... }:
let
  go = pkgs.go_1_27.overrideAttrs (_: {
    version = "1.27.4";
    src = inputs.go-src;
  });
  pigRelease = {
    "x86_64-linux" = {
      archive = "pig-0.8.0-linux-amd64.tar.gz";
      root = "pig-0.8.0-linux-amd64";
      hash = "sha256-5fQYixk7W5ciA5ycuDeLLb1i0a7rrtoaYliawTA+8jw=";
    };
    "aarch64-linux" = {
      archive = "pig-0.8.0-linux-arm64.tar.gz";
      root = "pig-0.8.0-linux-arm64";
      hash = "sha256-7Hq/fNNmUmzHbOLHL0oZXhO950j57JUSxcCZZaIvDoQ=";
    };
    "x86_64-darwin" = {
      archive = "pig-0.8.0-darwin-amd64.tar.gz";
      root = "pig-0.8.0-darwin-amd64";
      hash = "sha256-B95ehN1Mt2uXqugkgSt5kN/26dxXrASTlAw+0BLcWIE=";
    };
    "aarch64-darwin" = {
      archive = "pig-0.8.0-darwin-arm64.tar.gz";
      root = "pig-0.8.0-darwin-arm64";
      hash = "sha256-7wFAJzPUqfNCEUraMA9mFhoM4jq9hn5m7GcyE0Hmpd4=";
    };
  };
  system = pkgs.stdenv.hostPlatform.system;
  release = pigRelease.${system} or (throw "PiG 0.8.0 has no release archive for ${system}");
  pig = pkgs.stdenvNoCC.mkDerivation {
    pname = "pig";
    version = "0.8.0";
    src = pkgs.fetchurl {
      url = "https://github.com/MichaelKinsy/PiG/releases/download/v0.8.0/${release.archive}";
      hash = release.hash;
    };
    sourceRoot = release.root;
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      install -Dm755 pig "$out/bin/pig"
      install -Dm644 LICENSE "$out/share/licenses/pig/LICENSE"
      install -Dm644 NOTICE "$out/share/doc/pig/NOTICE"
      install -Dm644 THIRD_PARTY_NOTICES.md "$out/share/doc/pig/THIRD_PARTY_NOTICES.md"
      cp -R LICENSES "$out/share/licenses/pig/"
    '';
    meta = {
      description = "PiG terminal coding agent";
      homepage = "https://github.com/MichaelKinsy/PiG";
      mainProgram = "pig";
      platforms = builtins.attrNames pigRelease;
    };
  };
in
{
  languages.go = {
    enable = true;
    package = go;
  };

  env = {
    GOTOOLCHAIN = "local";
    CGO_ENABLED = "1";
  };
  packages = [ pkgs.git pkgs.tmux pig pkgs.jq ];

  scripts.check-pig-extension.exec = ''
    bash "$DEVENV_ROOT/scripts/check-pig-extension.sh" "$@"
  '';

  enterTest = "check-pig-extension";
}
