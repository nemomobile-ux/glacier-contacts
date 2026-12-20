#!/bin/bash
# Makes a new home folder for the UI test: an empty address book and contacts.vcf in Documents, to import. The ctest
# environment points HOME and the XDG folders into the new folder. The photo of Liam Murphy is a plain path in the
# new folder.
# Usage: prepare-home.sh HOME
set -e
rm -rf "$1"
mkdir -p "$1/Documents"
cp "$(dirname "$0")/avatar.png" "$1/"
sed "s|@HOME@|$1|" "$(dirname "$0")/contacts.vcf" > "$1/Documents/contacts.vcf"
