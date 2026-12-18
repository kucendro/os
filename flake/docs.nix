{
  nixdiag,
  nixpkgs,
  self,
  ...
}:

system:

let
  pkgs = nixpkgs.legacyPackages.${system};
in

nixdiag.lib.mkDocs {
  inherit pkgs;
  flake = self;
  title = "Personal infrastructure";
  indexPage = ../wiki/index.md;
  theme = "dark";
  extraAssets = {
    "img/boot.png" = ../display/boot.png;
    "img/nixdiag.svg" = "${nixdiag}/assets/logo.svg";
    "papers/maturita/pdf/preview.png" = ../papers/maturita/pdf/preview.png;
    "papers/maturita/pdf/main.pdf" = ../papers/maturita/pdf/main.pdf;
  };
  closures = true;

}
