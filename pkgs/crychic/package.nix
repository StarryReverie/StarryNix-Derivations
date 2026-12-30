{
  fetchFromGitHub,
  lib,
  pkgs,
  stdenvNoCC,
  updateUtils,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "crychic";
  version = "0.1.1-unstable-2026-12-30";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "crychic-dev";
    repo = "crychic";
    rev = "b3edf35718f7416e927c1366e2377062314d84ff";
    hash = "sha256-GdYHUO593XdwzCJ9etugZRsBsmgYWvDTRitVmBW+jx8=";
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
