{ lib, stdenv, fetchurl, installShellFiles }:
let
  release = builtins.fromJSON (builtins.readFile ./release.json);
  arch = { x86_64-linux = "amd64"; aarch64-linux = "arm64"; }.${stdenv.hostPlatform.system} or (throw "Unsupported t313dr1v3-bin platform");
in stdenv.mkDerivation {
  pname = "t313dr1v3-bin";
  inherit (release) version;
  src = if release.version == null then throw "Run just update-bin VERSION after publishing a release" else fetchurl {
    url = "https://github.com/soph13-d0t/t313dr1v3/releases/download/${release.version}/t313dr1v3-${release.version}-linux-${arch}.tar.gz";
    hash = release.hashes.${arch};
  };
  sourceRoot = ".";
  nativeBuildInputs = [ installShellFiles ];
  installPhase = ''
    runHook preInstall
    install -Dm755 t313dr1v3 $out/bin/t313dr1v3
    runHook postInstall
  '';
  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd t313dr1v3 \
      --bash <($out/bin/t313dr1v3 completion bash) \
      --zsh <($out/bin/t313dr1v3 completion zsh) \
      --fish <($out/bin/t313dr1v3 completion fish)
  '';
  meta = {
    description = "Telegram-backed cloud storage server (release binary)";
    mainProgram = "t313dr1v3";
    platforms = [ "x86_64-linux" "aarch64-linux" ];
  };
}
