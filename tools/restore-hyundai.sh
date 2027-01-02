#!/bin/sh
set -eu
cd /config/custom_components/tuya_local
y=devices/reventon_holtop_smart_erv.yaml
p=translations/pl.json
e=translations/en.json
hash() { sha256sum "$1" | cut -d' ' -f1; }
case "$(hash "$y")" in
  8dcf7698b9e9b55d6f3609f7e05d578c6c0203f79e9bdc7e6f0c79aaaa7bf259|216768c7476f695d0bd9fbe766c8e9798562fb059a039942c4713e545e49dc75) ;;
  *) echo "Profil YAML zmieniony. Przerwano, sprawdz nowa wersje."; exit 1;;
esac
t=$(mktemp -d .hrs.XXXXXX)
rollback=no
cleanup() {
  if [ "$rollback" = yes ]; then
    for f in "$y" "$p" "$e"; do cp -p "$b/$f" "$f" || echo "Przywroc recznie $b/$f"; done
  fi
  rm -rf "$t"
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP
mkdir -p "$t/devices" "$t/translations"
cat > "$t/$y" <<'PROFILE'
name: Rekuperator Hyundai HRS-PRO250
products:
  - id: ddrpa4plk6fsvz9l
    manufacturer: Hyundai
    model: HRS-PRO250

entities:
  - entity: fan
    translation_key: ventilation
    dps:
      - id: 101
        name: switch
        type: boolean

  - entity: number
    translation_key: supply_air_target_temperature
    class: temperature
    category: config
    dps:
      - id: 106
        name: value
        type: integer
        unit: C
        range:
          min: 10
          max: 25

  - entity: number
    translation_key: bypass_temperature_base
    class: temperature
    category: config
    dps:
      - id: 107
        name: value
        type: integer
        unit: C
        range:
          min: 5
          max: 30

  - entity: number
    translation_key: bypass_temperature_delta
    class: temperature_delta
    category: config
    dps:
      - id: 108
        name: value
        type: integer
        unit: C
        range:
          min: 2
          max: 15

  - entity: select
    translation_key: filter_life
    icon: mdi:air-filter
    category: config
    dps:
      - id: 109
        name: option
        type: string
        mapping:
          - dps_val: "45"
            value: 45 days
          - dps_val: "60"
            value: 60 days
          - dps_val: "90"
            value: 90 days
          - dps_val: "180"
            value: 180 days

  - entity: button
    translation_key: filter_reset
    category: config
    dps:
      - id: 110
        name: button
        type: boolean

  - entity: sensor
    class: carbon_dioxide
    hidden: true
    dps:
      - id: 111
        name: sensor
        type: integer
        unit: ppm
        class: measurement
        mapping:
          - dps_val: 0
            value: null

  - entity: sensor
    translation_key: air_quality
    class: enum
    dps:
      - id: 112
        name: sensor
        type: string
        force: true
        mapping:
          - dps_val: "0"
            value: unknown
          - dps_val: "1"
            value: excellent
          - dps_val: "2"
            value: good
          - dps_val: "3"
            value: moderate
          - dps_val: "4"
            value: poor

  - entity: sensor
    class: humidity
    dps:
      - id: 113
        name: sensor
        type: integer
        unit: "%"
        class: measurement
        mapping:
          - dps_val: 0
            value: null

  - entity: sensor
    class: pm25
    hidden: true
    dps:
      - id: 114
        name: sensor
        type: integer
        unit: μg/m³
        class: measurement
        mapping:
          - dps_val: 0
            value: null

  - entity: sensor
    translation_key: indoor_temperature
    class: temperature
    dps:
      - id: 117
        name: sensor
        type: integer
        unit: C
        class: measurement

  - entity: sensor
    translation_key: outdoor_temperature
    class: temperature
    dps:
      - id: 118
        name: sensor
        type: integer
        unit: C
        class: measurement

  - entity: binary_sensor
    class: problem
    category: diagnostic
    dps:
      - id: 119
        name: sensor
        type: bitfield
        mapping:
          - dps_val: 0
            value: false
          - value: true
      - id: 119
        name: fault_code
        type: bitfield

  - entity: binary_sensor
    translation_key: defrost
    category: diagnostic
    dps:
      - id: 122
        name: sensor
        type: boolean

  - entity: binary_sensor
    translation_key: filter_clean_due
    class: problem
    category: diagnostic
    dps:
      - id: 123
        name: sensor
        type: boolean

  - entity: sensor
    translation_key: filter_life
    class: duration
    category: diagnostic
    dps:
      - id: 126
        name: sensor
        type: integer
        unit: d


  # Raw values reported by Tuya.
  # Keep raw levels for comparison with Smart Life.
  - entity: sensor
    translation_key: supply_fan_speed_level_raw
    category: diagnostic
    hidden: true
    dps:
      - id: 102
        name: sensor
        type: string

  - entity: sensor
    translation_key: exhaust_fan_speed_level_raw
    category: diagnostic
    hidden: true
    dps:
      - id: 103
        name: sensor
        type: string

  - entity: binary_sensor
    translation_key: nine_step_fan_speed_mode
    category: diagnostic
    dps:
      - id: 125
        name: sensor
        type: boolean

  - entity: sensor
    translation_key: fault_code_raw
    category: diagnostic
    dps:
      - id: 119
        name: sensor
        type: bitfield


  # Smart Life displays DP values 0-9 as fan levels 1-10.
  - entity: number
    name: Nawiew (1-10)
    icon: mdi:fan-plus
    mode: slider
    dps:
      - id: 102
        name: value
        type: string
        range:
          min: 1
          max: 10
        mapping:
          - dps_val: "0"
            value: 1
          - dps_val: "1"
            value: 2
          - dps_val: "2"
            value: 3
          - dps_val: "3"
            value: 4
          - dps_val: "4"
            value: 5
          - dps_val: "5"
            value: 6
          - dps_val: "6"
            value: 7
          - dps_val: "7"
            value: 8
          - dps_val: "8"
            value: 9
          - dps_val: "9"
            value: 10
      - id: 125
        name: available
        type: boolean

  - entity: number
    name: Wywiew (1-10)
    icon: mdi:fan-minus
    mode: slider
    dps:
      - id: 103
        name: value
        type: string
        range:
          min: 1
          max: 10
        mapping:
          - dps_val: "0"
            value: 1
          - dps_val: "1"
            value: 2
          - dps_val: "2"
            value: 3
          - dps_val: "3"
            value: 4
          - dps_val: "4"
            value: 5
          - dps_val: "5"
            value: 6
          - dps_val: "6"
            value: 7
          - dps_val: "7"
            value: 8
          - dps_val: "8"
            value: 9
          - dps_val: "9"
            value: 10
      - id: 125
        name: available
        type: boolean
PROFILE
merge() {
  if [ "$(hash "$1")" = "$2" ] || [ "$(hash "$1")" = "$3" ]; then
    if [ "$(hash "$1")" = "$3" ]; then cp "$1" "$t/$1"; return; fi
    curl -fsSL "https://raw.githubusercontent.com/BudrysLP/tuya-local/b581f1bb39776f1e4c1db57a684e94fbeac856cd/custom_components/tuya_local/$1" -o "$t/$1"
    [ "$(hash "$t/$1")" = "$3" ] || exit 1
  else
    command -v jq >/dev/null || { echo "Potrzebny jq do scalenia nowej wersji"; exit 1; }
    jq -e --argjson patch "$4" 'select(.entity|type=="object") | . * $patch' "$1" > "$t/$1"
    if jq -e --argjson patch "$4" '. == (. * $patch)' "$1" >/dev/null; then cp "$1" "$t/$1"; fi
  fi
}
merge "$p" 412c7941bf868acb87310c4667b1c73bac65b886ee27989afa6f1af10e05a27b 7419743dd18d3fcb94e72c7ed6393744a4d65dd694f6cfc46170a43adfe0652d '{"entity":{"binary_sensor":{"defrost":{"name":"Odszranianie","state":{"off":"Nieaktywne","on":"Aktywne"}},"filter_clean_due":{"name":"Wymagane czyszczenie filtra"},"nine_step_fan_speed_mode":{"name":"Tryb 10-biegowy"}},"number":{"supply_air_target_temperature":{"name":"Zadana temp. nawiewu"},"bypass_temperature_base":{"name":"Próg bypassu"},"bypass_temperature_delta":{"name":"Zakres bypassu"}},"select":{"filter_life":{"name":"Okres wymiany filtra","state":{"45 days":"45 dni","60 days":"60 dni","90 days":"90 dni","180 days":"180 dni"}}},"sensor":{"indoor_temperature":{"name":"Temperatura wywiewu (RA)"},"outdoor_temperature":{"name":"Temperatura czerpni (OA)"},"supply_fan_speed_level_raw":{"name":"Nawiew – wartość surowa"},"exhaust_fan_speed_level_raw":{"name":"Wywiew – wartość surowa"},"fault_code_raw":{"name":"Kod błędu"}}}}'
merge "$e" 752acbb83de253d8129960ac4dfc66f9e6f001d21228938ad5828d5304864448 71ae07f06207992acf5ef674371917a690a8264d39a32f950b2342e24ed7f7df '{"entity":{"binary_sensor":{"filter_clean_due":{"name":"Filter clean due"},"nine_step_fan_speed_mode":{"name":"Ten-step fan speed mode"}},"number":{"supply_air_target_temperature":{"name":"Supply air target temperature"},"bypass_temperature_base":{"name":"Bypass temperature base"},"bypass_temperature_delta":{"name":"Bypass temperature delta"}},"select":{"filter_life":{"name":"Filter life","state":{"45 days":"45 days","60 days":"60 days","90 days":"90 days","180 days":"180 days"}}},"sensor":{"indoor_temperature":{"name":"Indoor temperature"},"outdoor_temperature":{"name":"Outdoor temperature"},"supply_fan_speed_level_raw":{"name":"Supply fan speed level (raw)"},"exhaust_fan_speed_level_raw":{"name":"Exhaust fan speed level (raw)"},"fault_code_raw":{"name":"Fault code (raw)"}}}}'
if cmp -s "$y" "$t/$y" && cmp -s "$p" "$t/$p" && cmp -s "$e" "$t/$e"; then echo "Profil Hyundai juz zainstalowany"; exit 0; fi
b=$(mktemp -d /config/backup-hrs-XXXXXX)
mkdir "$b/devices" "$b/translations"
for f in "$y" "$p" "$e"; do cp -p "$f" "$b/$f"; done
echo "Kopia: $b"
rollback=yes
for f in "$p" "$e" "$y"; do chmod 644 "$t/$f"; mv "$t/$f" "$f"; done
rollback=no
echo "Przywrocono Hyundai. Uruchom ha core restart"
