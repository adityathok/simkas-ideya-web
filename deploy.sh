#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Deploy SIMKAS Ideya landing page (Astro, statis) — dijalankan dari repo ini
# ---------------------------------------------------------------------------
# Alurnya:
#   cek tipe -> build -> rsync dist/ ke docroot -> smoke test via domain publik
#
# Yang perlu diingat:
#   - Domain produksi dibaca dari .env (PUBLIC_SITE_URL). Tanpa .env, Astro
#     memakai fallback https://example.com dan seluruh canonical/sitemap/RSS
#     jadi salah. Skrip ini menolak build dengan nilai contoh tersebut.
#   - Docroot /var/www/simkas-ideya-web-lp milik ubuntu:ubuntu, disajikan Caddy
#     (blok simkas.ideyaweb.com di /etc/caddy/Caddyfile). rsync pakai --delete,
#     jadi berkas di docroot yang tidak ada di dist/ akan hilang.
#   - .env TIDAK ikut ter-rsync; hanya isi dist/.
#
# Pemakaian:
#   ./deploy.sh                 cek + build + rsync + smoke test
#   ./deploy.sh --skip-check    lewati `astro check` (build sudah pasti lolos)
#   ./deploy.sh --skip-smoke    lewati verifikasi HTTPS setelah rsync
#   ./deploy.sh --dry-run       tampilkan aksi rsync tanpa menulis apa pun
# ---------------------------------------------------------------------------
set -euo pipefail

APP=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DIST=$APP/dist
DOCROOT=/var/www/simkas-ideya-web-lp
SITE=$(grep -E '^PUBLIC_SITE_URL=' "$APP/.env" 2>/dev/null | tail -1 | cut -d= -f2- || true)
SITE=${SITE//\"/}; SITE=${SITE//\'/}; SITE=${SITE// /}; SITE=${SITE%$'\r'}

RUN_CHECK=1
RUN_SMOKE=1
DRY=0

usage() {
	sed -n '2,22p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

for arg in "$@"; do
	case "$arg" in
		--skip-check) RUN_CHECK=0 ;;
		--skip-smoke) RUN_SMOKE=0 ;;
		--dry-run) DRY=1 ;;
		-h|--help) usage; exit 0 ;;
		*) echo "argumen tidak dikenal: $arg (pakai --help)" >&2; exit 2 ;;
	esac
done

step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

step "Memeriksa konfigurasi"
if [ ! -f "$APP/.env" ]; then
	echo "GAGAL: .env tidak ada. Salin contohnya lalu isi origin produksi:" >&2
	echo "  cp .env.example .env && \$EDITOR .env" >&2
	exit 1
fi
if [ -z "$SITE" ] || [[ "$SITE" == *example* ]]; then
	echo "GAGAL: PUBLIC_SITE_URL di .env kosong atau masih domain contoh ('$SITE')." >&2
	exit 1
fi
if [[ "$SITE" == */ ]]; then
	echo "GAGAL: PUBLIC_SITE_URL tidak boleh diakhiri garis miring ('$SITE')." >&2
	exit 1
fi
echo "origin   : $SITE"
echo "docroot  : $DOCROOT"

if [ ! -d "$APP/node_modules" ]; then
	step "Memasang dependency"
	npm ci --prefix "$APP"
fi

if [ "$RUN_CHECK" = 1 ]; then
	step "Pemeriksaan tipe (astro check)"
	npm run check --prefix "$APP"
fi

step "Build produksi"
npm run build --prefix "$APP"

step "Menerbitkan dist/ ke $DOCROOT"
SUDO=()
if [ ! -w "$DOCROOT" ]; then
	SUDO=(sudo)
fi
RSYNC=("${SUDO[@]}" rsync -a --delete --itemize-changes)
if [ "$DRY" = 1 ]; then
	RSYNC+=(--dry-run)
fi
RSYNC+=("$DIST/" "$DOCROOT/")
"${RSYNC[@]}"
if [ "$DRY" = 0 ] && [ "${#SUDO[@]}" -gt 0 ]; then
	"${SUDO[@]}" chown -R "$(id -un):$(id -gn)" "$DOCROOT"
fi

if [ "$DRY" = 1 ]; then
	step "Selesai (dry run, tidak ada perubahan)"
	exit 0
fi

step "Memeriksa hasil terbit"
grep -q "rel=\"canonical\" href=\"$SITE/\"" "$DOCROOT/index.html" \
	|| { echo "GAGAL: canonical di $DOCROOT/index.html tidak menunjuk $SITE" >&2; exit 1; }
echo "canonical: $SITE/"

if [ "$RUN_SMOKE" = 1 ]; then
	step "Smoke test HTTPS"
	fail=0
	for path in / /tentang/ /blog/ /rss.xml /sitemap-index.xml /favicon.svg; do
		code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "$SITE$path" || echo 000)
		printf '%s %s\n' "$code" "$path"
		[ "$code" = 200 ] || fail=1
	done
	if [ "$fail" = 1 ]; then
		echo "GAGAL: ada rute yang tidak 200. Cek 'systemctl status caddy' dan DNS domain." >&2
		exit 1
	fi
fi

step "Selesai: $SITE"
