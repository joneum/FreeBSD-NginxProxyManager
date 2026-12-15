# FreeBSD-NginxProxyManager

Distfile hosting for the FreeBSD port **www/nginx-proxy-manager**.

[Nginx Proxy Manager](https://github.com/NginxProxyManager/nginx-proxy-manager)
is a web interface for running nginx as a reverse proxy, with Let's Encrypt
certificates, redirections, TCP/UDP streams and access lists.

## What is in the releases?

Each release contains one file:

    nginx-proxy-manager-buildkit-<version>.tar.xz

It exists because the port must build offline (poudriere builds have no
network access) and upstream publishes neither its npm packages nor a built
web interface.

| Directory | Content |
|---|---|
| `backend/node_modules` | The runtime packages of the backend, installed from the pinned `backend/yarn.lock` of the upstream release.  The three native addons (`better-sqlite3`, `sqlite3`, `bcrypt`) are included as source only, the port compiles them |
| `frontend/node_modules` | The packages needed to build the web interface, installed from the pinned `frontend/yarn.lock` |

## Rebuilding the archive

`make-kits.sh` builds the archive from the upstream release:

    sh make-kits.sh 2.17.1 /path/to/output

It needs a network connection, Node.js with npm (npx fetches yarn 1), xz
and fetch(1), and has to run on FreeBSD amd64: the frontend toolchain
(esbuild, rolldown, the native TypeScript compiler) ships prebuilt binaries
for the platform it is installed on.  Install scripts are not run.  At the
end the script prints the SHA256 sum for the `distinfo` file of the port.

## Licensing

Nginx Proxy Manager is licensed under the MIT license. The npm packages in
the archive are covered by their respective upstream licenses.

What is in this repository, the README and the build script, is BSD
2-Clause, see [LICENSE](LICENSE). That covers neither the release artifacts
nor anything they are built from.

## Support the maintainer

If you like my work on FreeBSD ports, consider sponsoring me on
[GitHub Sponsors](https://github.com/sponsors/joneum).
