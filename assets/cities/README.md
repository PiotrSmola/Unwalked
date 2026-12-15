# Mapy offline

© [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
Bazy pochodne są dostępne na warunkach [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/).
Poniżej można pobrać kompletne bazy i ich metadane. Dane z 12 grudnia 2026 pochodzą z [wyciągów Geofabrik dla Polski](https://download.geofabrik.de/europe/poland.html).
Manifest zawiera granice wycinka, adres źródła, sumę SHA-256 oryginalnego pliku PBF oraz sumę SHA-256 wynikowego pliku JSON.

Każdy pakiet obejmuje centrum miasta. Długość sieci uwzględnia wszystkie zachowane odcinki, także te w osobnych fragmentach sieci. Dostępność przejść należy sprawdzać w terenie. Historia i współrzędne użytkownika pozostają poza tymi bazami.

| Miasto i baza | Metadane | Wycinek w km | Odcinki | Sieć w km |
| --- | --- | --- | ---: | ---: |
| [Białystok](bialystok/graph.json) | [Manifest](bialystok/manifest.json) | 2,0 × 2,0 | 6992 | 127,8 |
| [Bydgoszcz](bydgoszcz/graph.json) | [Manifest](bydgoszcz/manifest.json) | 2,0 × 2,0 | 6889 | 127,9 |
| [Gdańsk](gdansk/graph.json) | [Manifest](gdansk/manifest.json) | 2,0 × 2,0 | 8369 | 138,0 |
| [Gorzów Wielkopolski](gorzow/graph.json) | [Manifest](gorzow/manifest.json) | 2,0 × 2,0 | 6356 | 116,2 |
| [Katowice](katowice/graph.json) | [Manifest](katowice/manifest.json) | 2,0 × 2,0 | 6970 | 124,5 |
| [Kielce](kielce/graph.json) | [Manifest](kielce/manifest.json) | 2,0 × 2,0 | 9132 | 138,8 |
| [Kraków](krakow/graph.json) | [Manifest](krakow/manifest.json) | 2,0 × 2,0 | 7254 | 120,5 |
| [Lublin](lublin/graph.json) | [Manifest](lublin/manifest.json) | 2,0 × 2,0 | 5225 | 97,4 |
| [Łódź](lodz/graph.json) | [Manifest](lodz/manifest.json) | 2,0 × 2,0 | 5967 | 108,5 |
| [Olsztyn](olsztyn/graph.json) | [Manifest](olsztyn/manifest.json) | 2,0 × 2,0 | 6565 | 114,9 |
| [Opole](opole/graph.json) | [Manifest](opole/manifest.json) | 2,0 × 2,0 | 4165 | 75,6 |
| [Poznań](poznan/graph.json) | [Manifest](poznan/manifest.json) | 2,0 × 2,0 | 6193 | 109,7 |
| [Rzeszów](../rzeszow/graph.json) | [Manifest](../rzeszow/manifest.json) | 1,9 × 2,3 | 8258 | 137,9 |
| [Szczecin](szczecin/graph.json) | [Manifest](szczecin/manifest.json) | 2,0 × 2,0 | 7416 | 125,5 |
| [Toruń](torun/graph.json) | [Manifest](torun/manifest.json) | 2,0 × 2,0 | 11155 | 133,1 |
| [Warszawa](warszawa/graph.json) | [Manifest](warszawa/manifest.json) | 2,0 × 2,0 | 10079 | 159,5 |
| [Wrocław](wroclaw/graph.json) | [Manifest](wroclaw/manifest.json) | 2,0 × 2,0 | 10625 | 156,1 |
| [Zielona Góra](zielonaGora/graph.json) | [Manifest](zielonaGora/manifest.json) | 2,0 × 2,0 | 7516 | 125,4 |

## Odtwarzanie pakietu

Konwerter wybiera drogi piesze i odrzuca m.in. ograniczenia dostępu. Rozdziela drogi na wspólnych węzłach oraz co około 25 m. Zapisuje geometrię w lokalnym układzie metrycznym, a długości w milimetrach. Warstwa tła zawiera budynki, parki, drogi i wodę. Format opisano w [instrukcji dla Rzeszowa](../rzeszow/README.md). Pakiet Rzeszowa zachowuje dotychczasowe identyfikatory oraz położenie startu. Dla pozostałych miast start leży w największej spójnej części sieci, blisko środka wycinka.

Poniższy przykład odtwarza pakiet Krakowa z katalogu głównego projektu. Wymaga Pythona 3.11 lub nowszego, pakietu `osmium==4.4.0`, narzędzi `osmconvert`, `jq` i danych źródłowych o odpowiedniej sumie kontrolnej.

```bash
set -eu
manifest=assets/cities/krakow/manifest.json
url=$(jq -r '.source' "$manifest")
bounds=$(jq -r '.bounds | join(",")' "$manifest")
id=$(jq -r '.id' "$manifest")
title=$(jq -r '.title | split(" · ")[0]' "$manifest")
sha=$(jq -r '.sourceSha256' "$manifest")
out=$(mktemp -d)
curl -fL "$url" -o "$out/region.osm.pbf"
printf '%s  %s\n' "$sha" "$out/region.osm.pbf" | sha256sum --check
osmconvert "$out/region.osm.pbf" -b="$bounds" -h=36 --drop-author --drop-relations -o="$out/city.osm.pbf"
read -r -a box <<< "$(jq -r '.bounds | join(" ")' "$manifest")"
python tool/map_pack/build.py "$out/city.osm.pbf" "$url" --id "$id" --title "$title" --out "$out" --bounds "${box[@]}" --source-sha256 "$sha"
cmp "$out/graph.json" "assets/cities/$id/graph.json"
```

Po zmianie źródła, granic lub filtrów nadaj pakietowi nową wersję. Historia identyfikuje odcinki w obrębie konkretnego pakietu i wersji.
