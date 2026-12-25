{
  description = "My Point of View website";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/0bb8272318b4ca41bf0edc6224df3e3e3046b70d";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (system:
      let
        pkgs = import nixpkgs { inherit system; };
        # Keep in sync with .github/workflows/gh-pages.yml.
        version = "0.173.1";
        darwin = pkgs.stdenv.hostPlatform.isDarwin;
        platform = if darwin then "darwin-universal.pkg" else {
          x86_64-linux = "linux-amd64.tar.gz";
          aarch64-linux = "linux-arm64.tar.gz";
        }.${system};
        archive = pkgs.fetchurl {
          url = "https://github.com/gohugoio/hugo/releases/download/v${version}/hugo_${version}_${platform}";
          sha256 = {
            "linux-amd64.tar.gz" = "0cc7262712d5e0da6a391c2d50d5aad54c49a7a42cb5e26c34a0ff7621eb3ab7";
            "linux-arm64.tar.gz" = "30b7e9a83042e2696227d90fffd86068b51eab69f3de10c77eaae4556f554e5b";
            "darwin-universal.pkg" = "4b39047f7e357573c1737ad5a797af8fe0195cb81050de0d1053e668f86a99e5";
          }.${platform};
        };
        hugo = pkgs.runCommand "hugo-${version}" {} (
          (if darwin then ''
            ${pkgs.libarchive}/bin/bsdtar -xOf ${archive} Payload | ${pkgs.libarchive}/bin/bsdtar -xf -
          '' else ''
            tar -xzf ${archive} hugo
          '') + ''
            install -Dm755 hugo "$out/bin/hugo"
          ''
        );
      in {
        devShells.default = pkgs.mkShell {
          packages = [ hugo ];
        };
      });
}
