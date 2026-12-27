{ lib, stdenv, installShellFiles, buildGoModule, version, commit, buildDate, uiDist }:
buildGoModule {
  pname = "t313dr1v3";
  inherit version;
  src = lib.cleanSourceWith {
    src = ../.;
    filter = path: _type:
      !(builtins.elem (baseNameOf path) [
        ".git"
        "bin"
        "result"
        "dist"
        "node_modules"
        "test-results"
      ]);
  };
  vendorHash = "sha256-djM9xjlFwxNY9VaKZYQBBaJZGvExbnCgiwfsYAnvRZA=";
  subPackages = [ "cmd/t313dr1v3" ];
  env.CGO_ENABLED = "0";
  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
    "-X main.commit=${commit}"
    "-X main.date=${buildDate}"
  ];
  preBuild = ''
    cp -r ${uiDist} ui/dist
    chmod -R u+w ui/dist
  '';
  doCheck = false;
  nativeBuildInputs = [ installShellFiles ];
  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd t313dr1v3 \
      --bash <($out/bin/t313dr1v3 completion bash) \
      --zsh <($out/bin/t313dr1v3 completion zsh) \
      --fish <($out/bin/t313dr1v3 completion fish)
  '';
}
