{
  fetchFromGitHub,
  lib,
  rustPlatform,
  updateUtils,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nmlinkd";
  version = "0.5.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "SubZ69";
    repo = "nmlinkd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AZyAh6KPeIANw3DlAwC3xAkbWrwzqAtuoe8QhAcLIbw=";
  };

  cargoHash = "sha256-2KboWjehqTHbJ0U85Ib5V5bAyzmaZY7OL/9NRy6xvA4=";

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
