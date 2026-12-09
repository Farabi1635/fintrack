#!/usr/bin/env bash
# Mengunduh font (lisensi SIL OFL) ke assets/fonts agar aplikasi tetap bisa offline.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p assets/fonts
B=https://raw.githubusercontent.com/google/fonts/main/ofl
get() { curl -fsSL --retry 3 -o "assets/fonts/$2" "$B/$1/$2"; }
for w in Regular Medium SemiBold Bold ExtraBold; do get poppins "Poppins-$w.ttf"; done
for w in Regular Bold Black; do get lato "Lato-$w.ttf"; done
for w in Regular Bold; do get atkinsonhyperlegible "AtkinsonHyperlegible-$w.ttf"; done
echo "font ok"
