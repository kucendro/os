{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm,
  nodejs,
  go,
}:

let
  version = "0.16.4";

  src = fetchFromGitHub {
    owner = "home-operations";
    repo = "kromgo";
    tag = version;
    hash = "sha256-JyFVSbweWe8Jac5gHa/gmXwo2XZiisitOUg4UbaXBHk=";
  };

  assets = stdenv.mkDerivation (finalAttrs: {
    pname = "kromgo-assets";
    inherit version src;

    nativeBuildInputs = [
      go
      nodejs
      pnpm
      pnpmConfigHook
    ];

    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs) pname version src;
      inherit pnpm;
      fetcherVersion = 5;
      hash = "sha256-NS4lDKpV91s1k3WahhAlzjiAtUIISuIsi4zZ7K8pVtA=";
    };

    buildPhase = ''
      runHook preBuild
      export GOCACHE=$TMPDIR/go-cache GOPROXY=off GOTOOLCHAIN=local
      go run ./cmd/genassets
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      cp -r internal/kromgo/assets $out
      runHook postInstall
    '';
  });
in
buildGoModule {
  pname = "kromgo";
  inherit version src;

  vendorHash = "sha256-DN5GtG6prCKjIbpy3X+hrC5Jo5BK096unAtsLcaDWPU=";

  postConfigure = ''
    cp ${assets}/* internal/kromgo/assets/
  '';

  subPackages = [ "cmd/kromgo" ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${version}"
  ];

  meta = {
    description = "Expose PromQL query results as badges and graphs";
    homepage = "https://github.com/home-operations/kromgo";
    license = lib.licenses.agpl3Only;
    mainProgram = "kromgo";
  };
}
