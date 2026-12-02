#!/bin/sh
# Create a standalone, self-contained copy of a template (no ../common needed)
#
#   ./new-project.sh report ~/Latex/my-iter-report
#   ./new-project.sh slides ~/Latex/my-midterm-talk
#
# The copy gets its own styles/ipr-brand.tex, figures/logos/, .gitignore
# and a fresh git repository, and builds on its own with `make`.
set -eu

usage() { echo "usage: $0 report|slides DEST" >&2; exit 1; }
[ $# -eq 2 ] || usage

case "$1" in
  report) SRC=ipr-report-template ;;
  slides) SRC=ipr-beamer-template ;;
  *) usage ;;
esac
DEST=$2
case "$DEST" in "~"/*) DEST="$HOME/${DEST#"~/"}" ;; esac
HERE=$(cd "$(dirname "$0")" && pwd)

if [ -e "$DEST" ]; then
  echo "error: $DEST already exists" >&2; exit 1
fi

# 1. Copy the template without build output or generated PDFs
mkdir -p "$DEST"
rsync -a --exclude build/ --exclude '/*.pdf' --exclude .DS_Store \
  "$HERE/$SRC/" "$DEST/"

# 2. Bring the shared brand file and logos inside the project
cp "$HERE/common/ipr-brand.tex" "$DEST/styles/ipr-brand.tex"
mkdir -p "$DEST/figures/logos"
cp "$HERE"/common/logos/* "$DEST/figures/logos/"
cp "$HERE/LICENSE" "$DEST/LICENSE-template"   # MIT notice + logo exclusion

# 3. Point paths at the local copies
sed -i '' \
  -e 's|\\input{../common/ipr-brand}|\\input{styles/ipr-brand}|' \
  -e 's|shared IPR brand (../common)|IPR brand (styles/ipr-brand.tex)|' \
  "$DEST/styles/preamble.tex"
sed -i '' \
  -e 's|{../common/logos/}|{figures/logos/}|' \
  -e 's|\\input{../common/ipr-brand}|\\input{styles/ipr-brand}|' \
  "$DEST/styles/ipr-brand.tex"
sed -i '' \
  -e 's|^COMMON  := .*|COMMON  := $(wildcard figures/logos/*)|' \
  "$DEST/Makefile"

# 4. Git ignore file and fresh repository
cat > "$DEST/.gitignore" <<'EOF'
# LaTeX build output
build/
*.aux
*.log
*.toc
*.lof
*.lot
*.nav
*.snm
*.vrb
*.out
*.bbl
*.bcf
*.blg
*.run.xml
*.fdb_latexmk
*.fls
*.synctex.gz

# Generated PDFs (PDF figures in figures/ are still tracked)
/main.pdf
/handout.pdf
/handout-bw.pdf
/showcase.pdf
/print.pdf
/print-bw.pdf

# macOS
.DS_Store
EOF

git -C "$DEST" init -q -b main
git -C "$DEST" add -A

echo "Created $DEST (git repo initialised, files staged)."
echo "Next:  cd \"$DEST\" && make && git commit -m 'Start from IPR template'"
