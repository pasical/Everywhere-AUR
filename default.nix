{ pkgs }:
let
  inherit (pkgs) lib;
  packages = ./packages;
  policy = lib.importJSON ./state/aur-policy.json;
  available = lib.filter (tag:
    builtins.match "v[0-9]+\\.[0-9]+\\.[0-9]+(-canary\\.[0-9]+(\\.[0-9]+)*)?" tag != null
    && !(builtins.hasAttr tag policy.withdrawn_tags)
    && builtins.pathExists (packages + "/${tag}/generated/mirror.json")
  ) (builtins.attrNames (builtins.readDir packages));
  # These are the first official releases in each channel after the license change.
  releasesFor = isCanary: minimumTag:
    let
      tags = lib.filter (tag:
        (lib.hasInfix "-canary." tag) == isCanary && lib.versionAtLeast tag minimumTag
      ) available;
      manifests = map (tag: lib.importJSON (packages + "/${tag}/generated/mirror.json")) tags;
      verified = lib.filter (release:
        lib.toLower release.source_repository == "sylinko/everywhere"
        && builtins.hasAttr "Everywhere-Linux-x64-${release.tag}.tar.zst" release.sha256
      ) manifests;
    in lib.sort (a: b: lib.versionOlder b.tag a.tag) verified;
  package = release: pkgs.callPackage ./nix/everywhere-bin.nix { inherit release; };
  stable = releasesFor false "v0.9.0";
  canary = releasesFor true "v0.9.0-canary.20261124.30";
in
lib.optionalAttrs (stable != [ ]) { everywhere-bin = package (builtins.head stable); }
 // lib.optionalAttrs (canary != [ ]) { everywhere-canary = package (builtins.head canary); }
