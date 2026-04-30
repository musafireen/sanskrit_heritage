#!/usr/bin/env bash
set -euo pipefail

ensure_env() {
  if [[ -z "${!1-}" ]]; then
    echo "Required environment variable $1 is not set" >&2
    exit 1
  fi
}

for var in ZENDIR PLATFORM TRANSLIT LEXICON DISPLAY SERVERHOST SERVERPUBLICDIR SKTDIRURL CGIDIR CGIBINURL CGIEXT MOUSEACTION CAPTION SKTRESOURCES; do
  ensure_env "$var"
done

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

install -d -m 755 "${SERVERPUBLICDIR}" "${CGIDIR}" "${SKTRESOURCES}"

pushd /heritage/Zen >/dev/null
./configure
make world.opt
make configure
make
make install
popd >/dev/null

pushd /heritage/Heritage_Platform >/dev/null
./configure
make
rsync -a SITE/ "${SERVERPUBLICDIR}"
rsync -a cgi-bin/ "${CGIDIR}"
chmod 755 "${CGIDIR}"/*
popd >/dev/null
