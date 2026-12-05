{
  fetchFromGitHub,
  lib,
  rustPlatform,
  updateUtils,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nmlinkd";
  version = "0.5.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "SubZ69";
    repo = "nmlinkd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1TSywbX8B1Twe6HkOwnXvFDwvmtVZku/3dLMMcl31Po=";
  };

  cargoHash = "sha256-Mn+5foiWj1Yf9Zj9jdyaybFC22/Af8906cFRKB0VW7U=";

  passthru.updateScript =
    let
      baseUpdater = updateUtils.updateAuto {
        attrPath = [ "nmlinkd" ];
      };
    in
    lib.pipe baseUpdater [
      updateUtils.withFormatter
      updateUtils.withGitCommit
    ];

  meta = {
    description = "Native GNOME/KDE network indicator for systemd-networkd, iwd, dhcpcd.";
    homepage = "https://github.com/SubZ69/nmlinkd";
    changelog = "https://github.com/SubZ69/nmlinkd/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.starryreverie ];
  };
})
