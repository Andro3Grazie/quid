#!/bin/sh
# Builds the Release apps and checks them.
# Usage: scripts/build-release.sh [scheme] [version] [build number]
# By default it builds both apps, with the version and build number in project.yml.
set -e
cd "$(dirname "$0")/.."

scheme=${1:-All}
version=$2
build_number=$3
products=build/DerivedData/Build/Products/Release

rm -rf "$products"
xcodebuild -project Quid.xcodeproj -scheme "$scheme" -configuration Release \
    -derivedDataPath build/DerivedData -destination generic/platform=macOS \
    -onlyUsePackageVersionsFromResolvedFile -quiet \
    ${version:+"MARKETING_VERSION=$version"} \
    ${build_number:+"CURRENT_PROJECT_VERSION=$build_number"} build

for app in "$products"/*.app; do
    ./scripts/check-release.py "$app" $version $build_number
done
