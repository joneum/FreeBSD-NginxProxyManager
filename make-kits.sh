#!/bin/sh
#
# Builds the distfile of the FreeBSD port www/nginx-proxy-manager from the
# upstream release.  Usage: sh make-kits.sh <version> <output directory>
#
# Needs a network connection, Node.js with npm (npx fetches yarn 1), xz and
# fetch(1).  Run it on FreeBSD amd64: the frontend toolchain (esbuild,
# rolldown, the native TypeScript compiler) comes as prebuilt binaries for
# the platform it is installed on.
#
# Result:
#   nginx-proxy-manager-buildkit-<version>.tar.xz
#       backend/node_modules   runtime packages of the backend, without the
#                              compiled addons (the port builds them)
#       frontend/node_modules  packages to build the web interface

set -e

if [ $# -ne 2 ]; then
	echo "usage: $0 <version> <output directory>" >&2
	exit 1
fi

version=$1
out=$(cd "$2" && pwd)
work=$(mktemp -d /tmp/npm-kits.XXXXXX)
export HOME="${work}"
cd "${work}"

yarn="npx --yes yarn@1.22.22"

fetch -q -o upstream.tar.gz "https://github.com/NginxProxyManager/nginx-proxy-manager/archive/refs/tags/v${version}.tar.gz"
tar -xzf upstream.tar.gz
src="${work}/nginx-proxy-manager-${version}"

# Install scripts are not run: they would fetch prebuilt addons for other
# platforms.  better-sqlite3, sqlite3 and bcrypt are compiled by the port.
(cd "${src}/backend" && ${yarn} install --frozen-lockfile --production \
    --ignore-scripts --non-interactive --no-progress)
(cd "${src}/frontend" && ${yarn} install --frozen-lockfile \
    --ignore-scripts --non-interactive --no-progress)

mkdir -p kit/backend kit/frontend
mv "${src}/backend/node_modules" kit/backend/node_modules
mv "${src}/frontend/node_modules" kit/frontend/node_modules
rm -rf kit/frontend/node_modules/.vite kit/frontend/node_modules/.cache
tar -C kit -cJf "${out}/nginx-proxy-manager-buildkit-${version}.tar.xz" backend frontend

rm -rf "${work}"
(cd "${out}" && sha256 nginx-proxy-manager-buildkit-"${version}".tar.xz)
