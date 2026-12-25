{
  fetchFromGitHub,
  lib,
  pkgs,
  stdenvNoCC,
  updateUtils,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "crychic";
  version = "0.1.0-unstable-2026-12-25";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "crychic-dev";
    repo = "crychic";
    rev = "c32c758616b25d825a195af9296f735d1ce185d9";
    hash = "sha256-Hlo8Z7snQlPe8X/46UtDm3NxtL1ks50rJY1y/PXJSx0=";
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
