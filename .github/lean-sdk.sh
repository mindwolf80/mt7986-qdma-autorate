#!/bin/sh
# Run inside an OpenWrt SDK. Turns off its "build every stock package and kernel module"
# defaults, then selects only the packages named on the command line.
# usage: lean-sdk.sh <package> [package...]
set -e
[ $# -gt 0 ] || { echo "usage: lean-sdk.sh <package> [package...]" >&2; exit 1; }
[ -f Config-build.in ] || { echo "not an OpenWrt SDK: $(pwd)" >&2; exit 1; }
[ -f Config-build.in.orig ] || cp Config-build.in Config-build.in.orig
awk '/^config /{p = ($2 ~ /^PACKAGE_/)}
     p && /^\tdefault [ym]$/{print "\tdefault n"; next}
     {print}' Config-build.in.orig > Config-build.in
{
	echo '# CONFIG_ALL is not set'
	echo '# CONFIG_ALL_KMODS is not set'
	echo '# CONFIG_ALL_NONSHARED is not set'
	for p in "$@"; do echo "CONFIG_PACKAGE_$p=m"; done
} > .config
make defconfig
for p in "$@"; do
	grep -q "^CONFIG_PACKAGE_$p=m" .config || { echo "package not selected: $p" >&2; exit 1; }
done
