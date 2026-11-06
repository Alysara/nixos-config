{
  stdenv,
  lib,
  requireFile,
  autoPatchelfHook,
  qt6,
  rdma-core,
  ucx,
  e2fsprogs,
  elfutils,
  libtiff,
  # add more as autoPatchelfHook complains
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nsight_graphics";
  version = "2026.3.1.26224";

  src = requireFile {
    name = "nvidia_nsight_graphics_${finalAttrs.version}-linux_x64.run";
    # fill in after: nix-store --add-fixed sha256 <file>  (or nix hash file --sri <file>)
    hash = lib.fakeHash;
    message = ''
      Download the installer from
      https://developer.nvidia.com/downloads/assets/tools/secure/nsight-graphics/2026_3_1/linux_x64/nvidia_nsight_graphics_${finalAttrs.version}-linux_x64.run
      (requires an NVIDIA developer login), then run:
        nix-store --add-fixed sha256 nvidia_nsight_graphics_${finalAttrs.version}-linux_x64.run
    '';
  };

  nativeBuildInputs = [
    autoPatchelfHook
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwayland
    qt6.qtwebengine
    rdma-core
    ucx
    e2fsprogs
    elfutils
    libtiff
    stdenv.cc.cc.lib
  ];

  dontWrapQtApps = true;
  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    # makeself archive: extract without running the embedded installer
    sh $src --noexec --target extracted

    mkdir -p $out
    cp -r extracted/* $out/

    runHook postInstall
  '';

  autoPatchelfIgnoreMissingDeps = [
    "libcuda.so.1"
    "libnvidia-ml.so.1"
  ];

  meta = {
    description = "NVIDIA Nsight Graphics";
    homepage = "https://developer.nvidia.com/nsight-graphics";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
  };
})
