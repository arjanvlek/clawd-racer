#!/bin/bash
set -e

echo "=== Clawd Racer Build Script ==="

# Generate sound effects
echo "Generating sound effects..."
mkdir -p sounds

ffmpeg -y -f lavfi -i "sine=frequency=80:duration=1" -b:a 64k sounds/engine_idle.mp3 2>/dev/null
ffmpeg -y -f lavfi -i "sine=frequency=200:duration=1" -b:a 64k sounds/engine_high.mp3 2>/dev/null
ffmpeg -y -f lavfi -i "anoisesrc=d=0.3:c=pink:a=0.5" -b:a 64k sounds/collision.mp3 2>/dev/null
ffmpeg -y -f lavfi -i "anoisesrc=d=0.5:c=white:a=0.3" -af "highpass=f=2000,lowpass=f=6000" -b:a 64k sounds/screech.mp3 2>/dev/null
ffmpeg -y -f lavfi -i "sine=frequency=880:duration=0.2" -b:a 64k sounds/beep.mp3 2>/dev/null
ffmpeg -y -f lavfi -i "sine=frequency=1320:duration=0.3" -b:a 64k sounds/beep_go.mp3 2>/dev/null
echo "Sound effects generated."

# Compile with Haxe
echo "Compiling SWF..."
export HAXE_STD_PATH="/opt/homebrew/lib/haxe/std"
haxe build.hxml

echo "=== Build complete ==="
ls -la clawd-racer.swf
echo ""
echo "Open index.html in a browser with Ruffle extension to play!"
