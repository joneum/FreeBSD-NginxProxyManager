#!/bin/sh
#
# Builds the distfile of the FreeBSD port www/nginx-proxy-manager from the
# upstream release.  Usage: sh make-kits.sh <version> <output directory>
#
# Needs a network connection, Node.js with npm (npx fetches yarn 1), xz and
# fetch(1).  Run it on FreeBSD 15 or later, amd64: the frontend toolchain
# (rolldown, lightningcss) comes as prebuilt binaries for that platform.
# The web interface is therefore built here and not by the port: what
# comes out is HTML, JavaScript and CSS, the same for every architecture
# and release, so the port builds wherever the backend does.
#
# Result:
#   nginx-proxy-manager-kit-<version>.tar.xz
#       backend/node_modules   runtime packages of the backend, without the
#                              compiled addons (the port builds them)
#       frontend/dist          the web interface, built

set -e

if [ $# -ne 2 ]; then
	echo "usage: $0 <version> <output directory>" >&2
	exit 1
fi

version=$1
out=$(cd "$2" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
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

# The web interface: upstream's "yarn build", step by step.  The source
# carries a placeholder for the version, and the messages are compiled by
# locale-compile.mjs instead of formatjs, which is not among the packages.
(cd "${src}/frontend" &&
    sed -i '' -e "s|\"version\": \"2\\.0\\.0\"|\"version\": \"${version}\"|" package.json &&
    node "${here}/locale-compile.mjs" src/locale/src src/locale/lang &&
    node node_modules/typescript/bin/tsc &&
    node node_modules/vite/bin/vite.js build)

mkdir -p kit/backend kit/frontend
mv "${src}/backend/node_modules" kit/backend/node_modules
mv "${src}/frontend/dist" kit/frontend/dist
tar -C kit -cJf "${out}/nginx-proxy-manager-kit-${version}.tar.xz" backend frontend

rm -rf "${work}"
(cd "${out}" && sha256 nginx-proxy-manager-kit-"${version}".tar.xz)
