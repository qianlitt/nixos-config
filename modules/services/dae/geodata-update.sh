# Both units run in the same StateDirectory, on the same filesystem.
set -euo pipefail
if [[ $1 == init && -s current/geosite.dat && -s current/geoip.dat ]]; then
  exit 0
fi

stage=$(mktemp -d .stage.XXXXXXXX)
trap 'rm -rf -- "$stage"' EXIT
fetch() {
  curl --fail --silent --show-error --location --proto '=https' \
    --retry 2 --retry-max-time 50 --connect-timeout 10 --max-time 60 --output "$1" "$2" || return 1
  test -s "$1"
}
checksum() {
  local file="$1.dat" record
  fetch "$stage/$file.sha256sum" "$2.sha256sum" || return 1
  record=$(<"$stage/$file.sha256sum")
  if [[ ! ${record:0:64} =~ ^[[:xdigit:]]{64}$ || ${record:64} != "  $file" ]]; then
    echo "Invalid checksum record for $file" >&2
    return 1
  fi
  rm "$stage/$file.sha256sum"
  printf '%s\n' "${record,,}"
}

site_sum=$(checksum geosite "$GEOSITE_URL")
ip_sum=$(checksum geoip "$GEOIP_URL")
changed=false
prepare() {
  local file="$1.dat" url="$2" expected="$3"
  if [[ -s current/$file && $(cd current && sha256sum "$file") == "$expected" ]]; then
    ln "current/$file" "$stage/$file"
    return
  fi
  fetch "$stage/$file" "$url"
  if [[ $(cd "$stage" && sha256sum "$file") != "$expected" ]]; then
    echo "SHA-256 verification failed for $file" >&2
    exit 1
  fi
  changed=true
}
prepare geosite "$GEOSITE_URL" "$site_sum"
prepare geoip "$GEOIP_URL" "$ip_sum"

if [[ $changed == false ]]; then
  exit 0
fi

if [[ -d current ]]; then
  mv --exchange -T "$stage" current
else
  mv -T "$stage" current
fi

if [[ $1 == update ]] && systemctl is-active --quiet "$PROXY_UNIT"; then
  systemctl reload "$PROXY_UNIT"
fi
