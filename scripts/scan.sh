#!/usr/bin/env bash
# Runs the same scans on the Mac and in the pipeline.
# Usage: scripts/scan.sh code | packages | settings | images
#
# Trivy blocks on High or Critical weaknesses that have a fix. Ones with no fix are
# printed but don't block. The scanners only see a copy of the folders listed below,
# never secrets/ or private notes, and Trivy has no internet access while it reads them.
set -euo pipefail
cd "$(dirname "$0")/.."

SEMGREP_IMAGE=semgrep/semgrep:1.190.0-nonroot@sha256:450e7629f8bf35e13a25f1a0824c8cfebdebd08e7325823d8ac2cc8be189de45
TRIVY_IMAGE=aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa71fd9f7f54a36

work=$(mktemp -d "${TMPDIR:-/tmp}/chilltrace-scan.XXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir "$work/src"
git ls-files -co --exclude-standard -- backend db front scripts .github compose.yaml | tar -cf - -T - | tar -xf - -C "$work/src"
chmod -R a+rX "$work"

cache="$PWD/.scan-cache"
mkdir -p "$cache"
trivy() { # trivy <network> <arguments>
  local network=$1; shift
  docker run --rm --network "$network" --user "$(id -u):$(id -g)" --cap-drop ALL \
    --security-opt no-new-privileges:true -v "$cache:/cache" -v "$work:/scan:ro" \
    "$TRIVY_IMAGE" --cache-dir /cache --quiet "$@"
}

offline=(--skip-db-update --skip-java-db-update --offline-scan --skip-version-check)
block=(--severity HIGH,CRITICAL --ignore-unfixed --exit-code 1)
show=(--severity HIGH,CRITICAL --exit-code 0)

case "${1:-}" in
  code)
    docker run --rm --cap-drop ALL --security-opt no-new-privileges:true -v "$work/src:/src:ro" -w /src \
      "$SEMGREP_IMAGE" semgrep scan --metrics=off --error --no-git-ignore \
      --config p/python --config p/security-audit --config p/dockerfile --config p/github-actions .
    ;;
  packages)
    trivy bridge image --download-db-only
    trivy none fs --scanners vuln --include-dev-deps "${offline[@]}" "${show[@]}" /scan/src
    trivy none fs --scanners vuln --include-dev-deps "${offline[@]}" "${block[@]}" /scan/src
    ;;
  settings)
    trivy none config --skip-check-update --skip-version-check --severity HIGH,CRITICAL --exit-code 1 /scan/src
    ;;
  images)
    trivy bridge image --download-db-only
    status=0
    for image in backend db front; do
      docker save "chilltrace-$image:local" -o "$work/$image.tar"
      chmod a+r "$work/$image.tar"
      echo "== $image image"
      trivy none image --input "/scan/$image.tar" --scanners vuln,secret "${offline[@]}" "${show[@]}"
      trivy none image --input "/scan/$image.tar" --scanners vuln,secret "${offline[@]}" "${block[@]}" >/dev/null || status=1
    done
    [ "$status" = 0 ] || { echo "Blocked: a High or Critical weakness above has a fix." >&2; exit 1; }
    ;;
  *) echo "Usage: scripts/scan.sh code | packages | settings | images" >&2; exit 2 ;;
esac
echo "$1 scan passed"
