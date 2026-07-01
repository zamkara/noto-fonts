# noto-world

Builds 5 Arch Linux packages (`noto-fonts-{all,full,googlefonts,hinted,unhinted}`) from [notofonts/notofonts.github.io](https://github.com/notofonts/notofonts.github.io) fonts daily.

## Source files

Only two files matter:
- `.github/workflows/build.yml` — CI trigger, container setup, release
- `.github/scripts/build-packages.sh` — clone, generate PKGBUILD, makepkg

## Key constraints

- **makepkg cannot run as root** — must `useradd -m builder` + sudoers NOPASSWD, then `chown` workspace + `/tmp` to builder before `su builder -c`
- **PKGBUILD is generated at runtime** by heredoc in `build-packages.sh`, not committed
- **5 variants** looped: all, full, googlefonts, hinted, unhinted
- **Sparse clone** `--filter=blob:none --sparse` + `sparse-checkout set fonts/` — only `fonts/` is needed
- **Release tag** format: `build-YYYYMMDD-<run_id>` — unique per run
- **`gh release create`** uses auto-injected `GITHUB_TOKEN` env, runs inside `archlinux:latest` container (needs `github-cli` installed)

## Install path

All fonts go to `/usr/share/fonts/noto-fonts-<variant>/<fontfamily>/<variant>/<format>/<file>`.  
LICENSE from `fonts/LICENSE` installed to `/usr/share/licenses/noto-fonts-<variant>/`.

## Testing

Trigger via `workflow_dispatch` on GitHub Actions tab. No local test harness. To validate script syntax locally: `bash -n .github/scripts/build-packages.sh`.
