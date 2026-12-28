#!/bin/sh
# Builds or publishes the app for a tag. Run by .github/workflows/release.yml.
# vX.Y.Z-rc.N is Quid Beta, published as a pre-release. vX.Y.Z is Quid.
# Usage: scripts/release.sh build <tag>
#        scripts/release.sh publish <tag>   (with DRY_RUN=1 it only prints the command)
set -e
cd "$(dirname "$0")/.."

command=$1
tag=$2
version=${tag#v}               # e.g. 0.1.0-rc.1, for the zip name and the title
app_version=${version%-rc.*}   # e.g. 0.1.0, inside the app
build_number=${GITHUB_RUN_NUMBER:-1}
case $tag in
    v*-rc.*) app="Quid Beta" ;;
    v*) app="Quid" ;;
    *) echo "Wrong tag: $tag" >&2; exit 1 ;;
esac
archive="build/$(echo "$app" | tr ' ' '-')-$version.zip"

build() {
    ./scripts/build-release.sh "$app" "$app_version" "$build_number"
    rm -f "$archive"
    ditto -c -k --keepParent "build/DerivedData/Build/Products/Release/$app.app" "$archive"
}

publish() {
    [ -f "$archive" ] || { echo "Build it first: $archive is missing" >&2; exit 1; }
    set -- "$tag" "$archive" --verify-tag --title "$app $version" --generate-notes
    if [ "$app" = "Quid Beta" ]; then
        set -- "$@" --prerelease
    else
        previous=$(git tag --list 'v*' --merged "$tag" --sort=-version:refname | grep -v -e '-rc\.' | grep -vx "$tag" | head -n 1)
        [ -z "$previous" ] || set -- "$@" --notes-start-tag "$previous"
    fi
    if [ -n "$DRY_RUN" ]; then
        echo "Would run: gh release create $*"
    else
        gh release create "$@"
    fi
}

case $command in
    build) build ;;
    publish) publish ;;
    *) echo "Usage: scripts/release.sh build|publish <tag>" >&2; exit 1 ;;
esac
