#!/bin/bash
set -euo pipefail

CLONE_DIR="/tmp/notofonts"
OUTPUT_DIR="${GITHUB_WORKSPACE:-/tmp}/packages"
VARIANTS=("all" "full" "googlefonts" "hinted" "unhinted")
BUILD_DATE=$(date +%Y.%m.%d)
BUILD_REL=1

mkdir -p "$OUTPUT_DIR"

git clone --depth 1 --filter=blob:none --sparse \
  https://github.com/notofonts/notofonts.github.io.git "$CLONE_DIR"
cd "$CLONE_DIR"
git sparse-checkout set fonts/

for variant in "${VARIANTS[@]}"; do
  BUILD_DIR="/tmp/build-$variant"
  PKGNAME="noto-fonts-$variant"
  DEST_DIR="/usr/share/fonts/$PKGNAME"
  FLIST="/tmp/flist-$variant.txt"

  echo "=== Building $PKGNAME ==="
  rm -rf "$BUILD_DIR"
  mkdir -p "$BUILD_DIR"

  cd "$CLONE_DIR"
  case $variant in
    all) find fonts -type f > "$FLIST" ;;
    *)   find fonts -path "*/$variant/*" -type f > "$FLIST" ;;
  esac

  if [ ! -s "$FLIST" ]; then
    echo "WARNING: No files found for $variant, skipping..."
    continue
  fi

  cat > "$BUILD_DIR/PKGBUILD" << EOF
# Maintainer: Noto Fonts Arch Build
# Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)
pkgname=$PKGNAME
pkgver=$BUILD_DATE
pkgrel=$BUILD_REL
pkgdesc="Noto fonts ($variant variant) - all font families"
arch=('any')
license=('OFL')
source=()
sha256sums=()

package() {
  SRC="$CLONE_DIR"
  while IFS= read -r f; do
    rel="\${f#fonts/}"
    install -Dm644 "\$SRC/\$f" "\$pkgdir/$DEST_DIR/\$rel"
  done < $FLIST
  install -Dm644 "\$SRC/fonts/LICENSE" "\$pkgdir/usr/share/licenses/$PKGNAME/LICENSE"
}
EOF

  cd "$BUILD_DIR"
  PKGDEST="$OUTPUT_DIR" makepkg --noconfirm --syncdeps

  echo "=== $PKGNAME built successfully ==="
done

ls -lh "$OUTPUT_DIR"/*.pkg.tar.zst
