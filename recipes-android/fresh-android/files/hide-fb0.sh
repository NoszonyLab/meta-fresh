#!/bin/sh
mkdir -p /dev/graphics
[ -e /dev/graphics/fb0 ] || mknod -m 0666 /dev/graphics/fb0 c $1 $2
rm -f /dev/fb0
