#!/bin/sh
# Hyundai HRS-PRO250 personal HAOS profile. Does not restart HA or send device commands.
set -eu
cd /config
base=custom_components/tuya_local
profile=$base/devices/reventon_holtop_smart_erv.yaml
lang=$base/translations/pl.json
backup=/config/backup-hrs-pro250
url=https://raw.githubusercontent.com/BudrysLP/tuya-local/a54a1e24e58e74193aa094a36b54375f5dbf78d4/custom_components/tuya_local
check() {
    echo "$1  $2" | sha256sum -c -
}
test -s "$profile" && test -s "$lang" || exit 1
grep -q ddrpa4plk6fsvz9l "$profile" || exit 1
if [ -e "$backup" ]; then
    echo "Kopia już istnieje: $backup. Przerwano bez zmian."
    exit 1
fi
umask 022
stage=$(mktemp -d /config/.hrs-test.XXXXXX)
trap 'rm -rf "$stage"' EXIT
curl -fsSL "$url/devices/reventon_holtop_smart_erv.yaml" -o "$stage/profile"
curl -fsSL "$url/translations/pl.json" -o "$stage/pl"
check 28432b88bab6ddaac7830d3d8ce1df7c74532b69a0b84726588221f58d202b82 "$stage/profile"
check e176dfea6ca30c226d98bd09e6cee0294f17169b9f38bad083143dd8dabb4658 "$stage/pl"
check 412c7941bf868acb87310c4667b1c73bac65b886ee27989afa6f1af10e05a27b "$lang"
mkdir "$backup"
cp -p "$profile" "$backup/profile"
cp -p "$lang" "$backup/pl"
cat > "$backup/restore.sh" <<'RESTORE'
#!/bin/sh
set -eu
cd /config
cp -p backup-hrs-pro250/profile custom_components/tuya_local/devices/reventon_holtop_smart_erv.yaml
cp -p backup-hrs-pro250/pl custom_components/tuya_local/translations/pl.json
echo "Przywrócono kopię. Uruchom ponownie HA Core."
RESTORE
mv "$stage/profile" "$profile"
if ! mv "$stage/pl" "$lang"; then
    sh "$backup/restore.sh"
    exit 1
fi
echo "OK HRS-PRO250. Uruchom ponownie HA Core."
