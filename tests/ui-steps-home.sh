#!/bin/bash
# Fills a home folder with test files, then runs the application with that home folder.
# Usage: ui-steps-home.sh HOME APPLICATION
# The folder is made again at every start, so that a folder created in the last run does not stay.
set -e
TEST_HOME=$1
shift

rm -rf "$TEST_HOME"
mkdir -p "$TEST_HOME"
cd "$TEST_HOME"
mkdir -p Documents Downloads Music Pictures Videos "Empty folder"
printf 'Shopping list\n\n- milk\n- bread\n- apples\n' > Documents/notes.txt
printf 'This file may not be changed.\n' > Documents/read-only.txt
chmod 444 Documents/read-only.txt
cp "$(dirname "$0")/data/picture.png" Pictures/picture.png
printf 'not a picture\n' > Pictures/broken.png
# Names that a URL must encode
cp "$(dirname "$0")/data/picture.png" "Pictures/a b#1%.png"
cp "$(dirname "$0")/data/picture.png" "Pictures/žluť.png"
# A large text file, like a vCard with photos: 1.5 MB
awk 'BEGIN { for (i = 0; i < 20000; i++) printf "BEGIN:VCARD\nVERSION:3.0\nFN:Contact %05d\nTEL:+420%09d\nEND:VCARD\n", i, i }' \
	> Downloads/vcards.vcf
head -c 3000 /dev/zero > Downloads/archive.bin
printf 'boot: started\nboot: ready\n' > Downloads/system.log
# Longer than the screen, so that the text view can scroll
for i in $(seq 1 60); do
	printf 'service %d: started\n' "$i"
done >> Downloads/system.log
printf 'hidden\n' > .hidden-file

export HOME=$TEST_HOME
export XDG_CONFIG_HOME=$TEST_HOME/.config
export XDG_DATA_HOME=$TEST_HOME/.local/share
export XDG_CACHE_HOME=$TEST_HOME/.cache
exec "$@"
