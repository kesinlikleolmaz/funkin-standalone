#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
haxelib install lime
haxelib install openfl
haxelib install flixel
lime setup android
lime test android
