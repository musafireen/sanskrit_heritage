#!/usr/bin/env bash
set -euo pipefail

ensure_env() {
  if [[ "${!1+set}" != "set" ]]; then
    echo "Required environment variable $1 is not set" >&2
    exit 1
  fi
}

for var in ZENDIR PLATFORM TRANSLIT LEXICON DISPLAY SERVERHOST SERVERPUBLICDIR SKTDIRURL CGIDIR CGIBINURL MOUSEACTION CAPTION SKTRESOURCES; do
  ensure_env "$var"
done

CGIEXT="${CGIEXT-}"

eval "$(opam env)"

cat <<EOF > /heritage/Heritage_Platform/SETUP/config
ZENDIR='${ZENDIR}'
PLATFORM='${PLATFORM}'
TRANSLIT='${TRANSLIT}'
LEXICON='${LEXICON}'
DISPLAY='${DISPLAY}'
SERVERHOST='${SERVERHOST}'
SERVERPUBLICDIR='${SERVERPUBLICDIR}'
SKTDIRURL='${SKTDIRURL}'
CGIDIR='${CGIDIR}'
CGIBINURL='${CGIBINURL}'
CGIEXT='${CGIEXT}'
MOUSEACTION='${MOUSEACTION}'
CAPTION='${CAPTION}'
SKTRESOURCES='${SKTRESOURCES}'
EOF

mkdir -p /heritage/output/site /heritage/output/cgi-bin
# chmod 644 /heritage/output/site 
chmod 0777 /heritage/output/site 
chmod 0777 /heritage/output/cgi-bin
install -d -m 755 "${SERVERPUBLICDIR}" "${CGIDIR}" "${SKTRESOURCES}"

pushd ${ZENDIR} >/dev/null
make
make install
popd >/dev/null

pushd /heritage/Heritage_Platform >/dev/null
chmod +x configure
./configure
make -C ML reset_caches
make
sudo make install
# rsync -a SITE/ "${SERVERPUBLICDIR}"
# rsync -a cgi-bin/ "${CGIDIR}"
sudo chmod 755 "${CGIDIR}"/*
popd >/dev/null
