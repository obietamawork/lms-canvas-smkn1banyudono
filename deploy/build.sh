#!/usr/bin/env bash
#
# Builds the production images for this Canvas install.
#
#   bash deploy/build.sh          # base (slow, ~30-60 min) + final image
#   bash deploy/build.sh final    # final image only (seconds): use after
#                                 # editing deploy/config or deploy/nginx
#
# The base image is built from a `git archive` stream of the current working
# tree (committed files plus your uncommitted and untracked changes), so the
# image always gets LF line endings and real symlinks regardless of how the
# files look on a Windows disk. Git-ignored files never reach the image.
set -euo pipefail

cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"

BASE_IMAGE="${BASE_IMAGE:-smk-canvas-base:latest}"
IMAGE="${IMAGE:-smk-canvas:latest}"

build_base() {
  # Snapshot the working tree into a throwaway index so the real index and
  # the working tree are left untouched.
  local tmp_dir tmp_index tree
  tmp_dir="$(mktemp -d)"
  tmp_index="$tmp_dir/index"
  trap 'rm -rf "$tmp_dir"' RETURN
  GIT_INDEX_FILE="$tmp_index" git read-tree HEAD
  GIT_INDEX_FILE="$tmp_index" git -c core.autocrlf=input -c core.safecrlf=false add -A
  tree="$(GIT_INDEX_FILE="$tmp_index" git write-tree)"
  echo "==> building $BASE_IMAGE from tree $tree"

  # deploy/ is left out so that editing deploy files never invalidates the
  # slow layers; the Dockerfile itself rides along as Dockerfile.base.
  git -c core.autocrlf=false archive --format=tar \
    --add-file=deploy/Dockerfile.base "$tree" -- . ':(exclude)deploy' |
    docker buildx build --progress=plain -f Dockerfile.base -t "$BASE_IMAGE" -
}

build_final() {
  echo "==> building $IMAGE on top of $BASE_IMAGE"
  docker buildx build --build-arg "BASE_IMAGE=$BASE_IMAGE" \
    -f deploy/Dockerfile -t "$IMAGE" deploy
}

case "${1:-all}" in
  all) build_base && build_final ;;
  base) build_base ;;
  final) build_final ;;
  *) echo "usage: $0 [all|base|final]" >&2 && exit 2 ;;
esac
