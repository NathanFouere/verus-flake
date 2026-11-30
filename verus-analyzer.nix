{ lib
, rustPlatform
, fetchFromGitHub
, cargo
, rustfmt
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "verus-analyzer";
  version = "2026-09-25";

  src = fetchFromGitHub {
    owner = "verus-lang";
    repo = "verus-analyzer";
    tag = finalAttrs.version;
    hash = "sha256-RdMIt7K627j7ONrj7pakkcUlExfcRo/8W0M6HK2ya2A=";
  };

  cargoHash = "sha256-hdDNSWf/zk/AIcnGSfvhI3ugUSJ/betDWMxhMdFIwmI=";

  nativeCheckInputs = [ cargo rustfmt ];

  doCheck = false;

  postInstall = ''
    mv $out/bin/rust-analyzer $out/bin/verus-analyzer
  '';

  meta = {
    homepage = "https://github.com/verus-lang/verus-analyzer/";
    description = "A Verus compiler front-end for IDEs (derived from rust-analyzer)";
    license = lib.licenses.mit;
    mainProgram = "rust-analyzer";
    platforms = [
      "x86_64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
      "x86_64-windows"
    ];
  };
})
