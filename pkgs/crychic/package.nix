{
  fetchFromGitHub,
  lib,
  pkgs,
  stdenvNoCC,
  updateUtils,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "crychic";
  version = "0.1.0-unstable-2026-12-26";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "crychic-dev";
    repo = "crychic";
    rev = "633dd2f33687f94a33f1e30613e133c8fc9388cc";
    hash = "sha256-Uca7QLqvU7R7wjD1LxByb0y4qgbSag8cIIpUhioPXOs=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    ln -s ${finalAttrs.passthru.innerDrv}/bin $out/bin
    ln -s ${finalAttrs.passthru.innerDrv}/share $out/share

    runHook postInstall
  '';

  passthru = {
    innerDrvScope = pkgs.extend (
      import "${finalAttrs.src}/nix/pkgs/default.nix" {
        sourceInfo = {
          shortRev = lib.strings.substring 0 8 finalAttrs.src.rev;
        };
      }
    );

    innerDrv = finalAttrs.passthru.innerDrvScope.crychic;

    updateScript =
      let
        baseUpdater = updateUtils.updateAuto {
          attrPath = [ "crychic" ];
          extraArgs = [ "--version=branch=main" ];
        };
      in
      lib.pipe baseUpdater [
        updateUtils.withFormatter
        updateUtils.withGitCommit
      ];
  };

  meta = {
    description = "Gu Gu Ga Ga matrix client";
    homepage = "https://crychic.moe";
    mainProgram = "crychic";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = [ lib.maintainers.starryreverie ];
  };
})
