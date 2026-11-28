{ lib
, rustPlatform
, fetchFromGitHub
, makeBinaryWrapper
, rust-bin
, rustup
, z3
, git
, pkg-config
, zstd
}:

# copied on https://github.com/paulliebsch/verus-flake/blob/master/verus.nix

let
  version = "0.2026.11.22.1ce6a59";
  src = fetchFromGitHub {
    owner = "verus-lang";
    repo = "verus";
    tag = "release/${version}";
    hash = "sha256-q5hRUxCWp8maT+tN9Gyw1Jhy/uCL42ZlRJd/cW6ku0k=";
    leaveDotGit = true;
  };
  vargo = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "vargo";
    inherit version src;

    sourceRoot = "source/tools/vargo";

    cargoHash = "sha256-7xawiFVEve86GeOJnqawF1jn8dzk37Nik+YQGTrjKKA=";

    meta = meta // { mainProgram = "vargo"; };
  });
  meta = {
    homepage = "https://github.com/verus-lang/verus";
    description = "Verified Rust for low-level systems code";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ stephen-huan ];
    platforms = [
      "x86_64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
      "x86_64-windows"
    ];
  };
in
rustPlatform.buildRustPackage {
  pname = "verus";
  inherit version src;

  sourceRoot = "source/source";

  cargoHash = "sha256-I0XQX/sunECvapzeekTvpEAv86vXGWqiZiipkr5CPIc=";

  nativeBuildInputs = [ makeBinaryWrapper rust-bin rustup vargo z3 git pkg-config ];

  buildInputs = [ rustup z3 zstd ];

  preBuild = ''
    export HOME=$TMPDIR
    git config --global --add safe.directory "*"
  '';

  buildPhase = ''
    runHook preBuild

    ln -s ${lib.getExe z3} ./z3
    vargo build --release

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r target-verus/release -T $out

    mkdir -p $out/bin
    ln -s $out/verus $out/bin/verus
    ln -s $out/rust_verify $out/bin/rust_verify
    ln -s $out/cargo-verus $out/bin/cargo-verus
    ln -s $out/z3 $out/bin/z3

    wrapProgram $out/bin/verus --prefix PATH : ${lib.makeBinPath [ rustup ]}

    runHook postInstall
  '';

  # no tests, verified when built
  doCheck = false;

  passthru = { inherit vargo; };

  meta = meta // { mainProgram = "verus"; };
}
