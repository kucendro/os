pkgs:

with pkgs;
[
  unzip
  nodejs
  pnpm
  cargo
  rustc
  rust-analyzer
  clippy
  rustfmt
  gcc
  clang
  gnumake
  python315
  autoconf
  automake
  libtool
  pkg-config
  nixfmt
  inetutils
  just
  lefthook
  sqlx-cli
  jdk25
  (maven.override { jdk_headless = jdk25; })
  graphify
  php
]
++ lib.optionals stdenv.hostPlatform.isLinux [ gccgo15 ]
