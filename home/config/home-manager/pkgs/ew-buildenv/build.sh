#!/usr/bin/env bash

set -euo pipefail

if [[ $# != 2 || $1 != --alsi ]]; then
  echo "Usage: $0 --alsi {alsi22|alsi24}" >&2
  exit 2
fi

case $2 in
  alsi22) base_image=jammy ;;
  alsi24) base_image=noble ;;
  *) echo "Unsupported ALSI version: $2" >&2; exit 2 ;;
esac

docker buildx build \
  --tag ew-buildenv:"$2" \
  --network host \
  --ssh default \
  --build-arg BASE_IMAGE="$base_image" \
  --build-arg BUILD_OS="$2" \
  .
