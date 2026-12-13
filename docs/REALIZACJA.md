# Unwalked • instrukcja realizacji

Czytaj kolejno z zadaniami U01–U10 w PLAN.md. Fragmenty są decyzjami startowymi, a progi GPS wymagają kalibracji. Domyślna platforma to Android. Dla każdej funkcji dodaj tekst polski i angielski, stan pusty, stan błędu i odpowiedni test.

## U01 • pierwsza interaktywna mapa

1. Uruchom `bash tool/check.sh`. Otwórz `assets/spacer-demo.json` i `lib/domain/discovery.dart`. W pliku ćwiczeniowym współrzędne są w metrach, oś Y rośnie w dół. Pierwsze ID to litery A–O. Nazwy krawędzi są parami liter tylko w tym przykładzie.
2. W `lib/features/map/domain/` dodaj `Node, TrackEdge, AreaGraph, Coverage`. Użyj jawnych ID i dwóch referencji na końce, nie łącz wielocyfrowych ID w napis bez separatora. Oddziel geometrię krawędzi od stanu odkrycia. Model może wczytywać przykład za pośrednictwem `DemoGraphAdapter`.
3. Zwaliduj brakujące końce, duplikaty ID, niepoprawne długości, błędne współrzędne i spójność kandydatów. Zamień dane dynamiczne na niezmienne modele. Oblicz wynik ponownie z krawędzi, bez zaufania polom `new_m` i `after_m`.
4. W `lib/features/map/ui/area_canvas.dart` umieść `InteractiveViewer`, `TransformationController` i `CustomPaint`. Narysuj warstwy tła, sieci, odkryć, propozycji i startu. Inwersja macierzy przez `toScene` przenosi dotyk do układu mapy. Porównuj odległość od polilinii z tolerancją zależną od skali. Zwalniaj kontroler.
5. U góry pokaż pokrycie. Pod mapą wybór trasy i przycisk symulacji. Podpis „Przykład” musi być stale widoczny. Uwzględnij tekstowy odpowiednik wyboru odcinka. Oddziel wynik symulacji od trwałej historii.
6. Testy — 22 krawędzie po 200 m, 13 już odwiedzonych, 2600 / 4400 przed wyjściem. Trasa A ma 1400 nowych metrów, B ma 800. Po przejściu obu pokrycie wynosi 100%. Ponowienie trasy A nie dodaje nic. Przetestuj wybór po powiększeniu oraz skalę tekstu 200%.

## U02 • baza i historia

Dołącz zestaw danych z WARSZTAT.md w osobnym kroku. W `lib/core/db/` oddziel prywatną bazę użytkownika od publicznego pliku mapy. Włącz klucze obce i jawne migracje. Przykładowe kolumny:

| Zbiór | Klucz i zawartość |
|---|---|
| Pakiet mapy | areaId, revision, CRS, bounds, sourceDate, odblUrl, payloadSha256 |
| Węzły i drogi | nodeId, x, y oraz edgeId, fromId, toId, points, lengthMm, allowedDirections, sourceWayId |
| areas | (areaId, revision), nazwa i wskaźnik pliku mapy |
| walks | id, areaId, revision, startedAtUtc, endedAtUtc, durationMs, measuredMm, status |
| walk_edges | (walkId, edgeId), confidence, localOrder. Unikalne odcinki dla danej wersji |
| walk_path | (walkId, seq), edgeId, direction. Pozwala odtworzyć powtórki podczas marszu |
| exclusions | (areaId, revision, edgeId), excludedAtUtc, opcjonalna notatka |
| targets | id, areaId, tydzień lokalny, cel w metrach |

- Długości przechowuj jako liczby całkowite. Dystans spaceru to suma odległości po filtracji z powtórzeniami, pokrycie liczy każdy ID tylko raz. Wykluczenia trasy nie zmieniają historycznego mianownika bez jawnej nowej wersji.
- `WalkRepository.commitDraft` zapisuje spacer, odcinki i ścieżkę w transakcji. Powtórzenie używa tego samego ID. `watchCoverage(area, revision)` oblicza zbiór `DISTINCT edgeId` z zakończonych marszów. Wycofanie usuwa zależności w transakcji. Po usunięciu wcześniejszego spaceru przelicz daty odkrycia z pozostałych.
- Riverpod dostarcza pakiet, repozytorium i strumień postępów. Aktualna kamera, zaznaczenie i filtr należą do UI. Po migracji sprawdź zachowanie istniejących danych, błąd w środku zapisu i restart aplikacji.

## U03 • odtwarzanie i dopasowanie śladu

Interfejs `LocationSource` zwraca próbki zawierające czas UTC, czas monotoniczny, współrzędne i dokładność. `ReplaySource` czyta sztuczne sekwencje z `test/fixtures/tracks`. Ta sama funkcja dopasuje później ślad z Androida.

1. W małym obszarze zamień WGS84 na wspólny lokalny układ w metrach. Dla środka (φ₀, λ₀) i kątów w radianach można zacząć od x = R · cos(φ₀) · (λ − λ₀) oraz y = R · (φ₀ − φ), R = 6 371 000 m. Dla większych obszarów użyj właściwego odwzorowania. Nie mieszaj metrów i stopni.
2. Dziel długie krawędzie przy skrzyżowaniach, potem co ok. 25 m. Zachowuj metadane oryginału i węzły łączące. Dla każdej krawędzi zapisz prostokąt ograniczający w komórkach siatki np. 50 m.
3. Odrzuć malejący czas, pozycje o niskiej jakości oraz oczywiste skoki. Zdarzenie po pauzie lub przerwie ponad 20 s nie łączy się z poprzednim. Pomiń dryf przy postoju. Początkowa dokładność maks. 20 m jest hipotezą. Loguj do testów przyczyny odrzucenia bez lokalizacji.
4. Szukaj kandydatów w sąsiednich komórkach. Dla każdego wylicz rzut na najbliższy fragment krawędzi, pozycję wzdłuż drogi i różnicę kierunku. Wybierz ciąg zgodny z połączeniami sieci i czasem przejścia. Nie przeskakuj przez brakujący most. W razie remisu oznacz niepewność.
5. Złącz przedziały tego samego ID w ramach ciągłego przejścia. Próg pokrycia roboczo wynosi 80%. Traktuj bardzo krótkie łączniki osobno — można je zaliczyć, jeżeli są jedynym wiarygodnym połączeniem kolejnych próbek.
6. Zwróć `MatchResult(accepted, uncertain, gaps, distanceMm)`. Cięższe obliczenia wykonuj poza głównym izolatem. Dopasowanie po zakończeniu jest prostsze niż próba rozstrzygania każdej próbki w czasie rzeczywistym.

**Testy.** Trasa tam i z powrotem, marsz obok równoległej ulicy, postój przez 10 minut, słaby GPS na rogu, dwa poziomy wiaduktu, wyjazd poza granicę, brak zgody w połowie marszu. Przy luce zachowaj obie części i nie dodawaj dystansu między nimi.

## U04 • prawdziwe dane i proces tworzenia mapy

Pierwszy obszar wybierz wokół znanych, publicznie dostępnych ulic. Nie zakładaj miejsca zamieszkania właściciela. Poinformuj go o wyborze przed publikacją mapy. Zestaw demonstracyjny pozwala wcześniej zamknąć U01–U03.

1. Na komputerze użyj wolnego narzędzia osmium-tool i skryptu w Pythonie 3 z biblioteką standardową lub własnego programu Dart. Pobierz właściwy wycinek regionalny PBF z Geofabrik. Zapisz datę i SHA-256. Nie korzystaj z płatnych geokoderów, serwerów tras ani publicznych kafelków offline.
2. Wytnij okolicę. Zmienne WEST, SOUTH, EAST, NORTH oznaczają granice w stopniach, długość przed szerokością. Wybierz świeżą nazwę pliku wynikowego. Wywołania zakładają zainstalowane osmium-tool.

```bash
osmium extract -b "$WEST,$SOUTH,$EAST,$NORTH" -s complete_ways region.osm.pbf -o area.osm.pbf
osmium cat area.osm.pbf -f osm -o area.osm
sha256sum area.osm.pbf
```

3. W `tool/map_pack/` utwórz konwerter, który czyta strumieniowo węzły i drogi. Obetnij sieć do właściwej granicy po ekstrakcji pełnych dróg. Nie łącz dróg, które przecinają się wyłącznie graficznie. Użyj rzeczywistych współdzielonych węzłów i poziomów.
4. Jawnie dopuszczaj publiczne połączenia piesze. Zacznij od sprawdzonych footway, pedestrian, living_street i residential. Uwzględnij chodniki, przejścia i bezpieczne dojścia. Odrzuć motorway, construction, wejścia prywatne, zakazy piesze, niepewne bariery, ograniczenia warunkowe bez obsługi i brak legalnego przejścia. Jeśli chodnik ma osobną geometrię, nie naliczaj obok niego równolegle jezdni. Zweryfikuj lokalne zasady i teren. Brak danych nie jest gwarancją przejścia.
5. Pakiet `manifest.json + graph.json` ma wersję, jednostki, źródło, datę, granicę, licencję i sumę pliku grafu. Zapisuj stabilne identyfikatory w obrębie wersji. Na start dołącz jeden mały pakiet do APK. Później udostępnij import osobnych plików przez Android Storage Access Framework. Sprawdź wielkość, schemat, sumę, zakresy, referencje i duplikaty przed aktywacją. SHA-256 służy wykrywaniu zmian, nie potwierdza autora.
6. Umieść widoczny tekst „© OpenStreetMap contributors” i link do licencji. Włącz ODbL 1.0, źródło, opis zmian i link do bezpłatnej kopii maszynowej publicznej pochodnej bazy. Nie dołączaj prywatnych przejść. Informacje i linki mają być dostępne również z ustawień. Dla fikcyjnego grafu podpisz „Dane przykładowe”.

## U05 • Android i praca z zablokowanym ekranem

- Zaimplementuj minimalny `WalkService.kt`, `TrackJournal.kt` i `MainActivity.kt`. Kanał `pl.piotrsmola.unwalked/walk` obsługuje start, pause, resume, stop, status, recover i discard. `EventChannel` przekazuje aktualizacje, gdy UI jest podłączone. Natywna usługa jest właścicielem aktywnej sesji.
- W manifeście dodaj ACCESS_COARSE_LOCATION, ACCESS_FINE_LOCATION, FOREGROUND_SERVICE, FOREGROUND_SERVICE_LOCATION i POST_NOTIFICATIONS dla właściwych API. Usługa ma `android:foregroundServiceType="location"` oraz `android:exported="false"`. Nie żądaj ACCESS_BACKGROUND_LOCATION. Na nowszym Androidzie poproś o przybliżoną i dokładną lokalizację łącznie, gdy użytkownik rozpoczyna spacer. Przy niedokładnej proponuj sam podgląd mapy.
- Uruchom usługę, gdy aktywność jest widoczna i po przyznaniu odpowiednich uprawnień. Dla API 26+ użyj kanału powiadomień i wywołania startForegroundService, a następnie niezwłocznie startForeground z powiadomieniem. Na API 33+ obsłuż odmowę powiadomień. Informacja w usłudze pozostaje wymagana, a samo uprawnienie do powiadomień nie jest warunkiem uruchomienia usługi. Zapewnij przycisk Stop w aplikacji.
- Zacznij od systemowego LocationManager. Przetestuj próbki co ok. 3–5 s i zmianę rzędu kilku metrów. To preferencje, nie gwarantowane odstępy. Unikaj wymogu Google Play Services. Brak GPS, cofnięcie zgody i błąd systemowy mają kończyć zapis w kontrolowany sposób.
- Usługa utrwala w prywatnym katalogu krótki dziennik zdarzeń z ID sesji i rosnącą sekwencją. Pauza wyłącza pomiary. Stop usuwa nasłuch, zamyka plik i kończy usługę. Po zabiciu procesu zaoferuj odzyskanie lub odrzucenie szkicu. Bez samoczynnego wznowienia po restarcie. Po zatwierdzeniu bazy usuń surowe punkty, a po przerwanym czyszczeniu posprzątaj raz przy starcie.

## U06 • odbiór pierwszej wersji osobistej

Stany to gotowy, oczekiwanie na pozycję, rejestrowanie, pauza, analiza, podgląd, zapisany lub odrzucony. Powtórne naciśnięcie Stop i dwukrotny zapis mają być bezpieczne. Porównaj pięć spacerów z ręcznie opisanym wzorcem. Mierz poprawnie rozpoznane metry względem wszystkich oczekiwanych i błędnie zaliczone względem wszystkich zaliczonych. Odnotuj model telefonu, wersję systemu, długość próby i baterię na godzinę. Nie kopiuj prywatnych śladów do repozytorium. Do czasu rzeczywistej próby oznacz test terenowy jako niewykonany.

## U07 • dobieranie trasy

1. Utwórz graf skierowany do planowania oraz wspólną tożsamość obu kierunków do zaliczania. Źródłem kosztu jest dodatnia długość. Usuń z planowania zamknięte drogi i krawędzie bez prawa przejścia.
2. Z wybranego węzła policz odległości w przód i na odwróconym grafie. Pomijaj punkty bez powrotu lub poza budżetem 110% celu. Wybierz maksymalnie 24 kandydatów rozłożonych kątowo blisko nowych ulic.
3. Dla punktów i ograniczonej liczby par buduj pętle przez Dijkstrę. Zwiększ koszt ponownego użycia już wybranej drogi, nigdy nie dawaj ujemnych wag. Oceniaj rzeczywisty dystans po długościach fizycznych. Usuń duplikaty kierunków, preferuj alternatywy z innym przebiegiem.
4. Filtruj ±10%, potem sortuj po nowych metrach malejąco, powtarzanych metrach rosnąco, błędzie dystansu rosnąco i stabilnym ID. Oddziel metodę tworzenia kandydatów od testu rankingu A/B. Ogranicz liczbę wyszukiwań, pozwól anulować i ignoruj spóźnione odpowiedzi. Wynik to propozycja, użytkownik ocenia warunki w terenie.

## U08–U10 • wykończenie i wydanie

- U08. Cele tygodniowe licz z lokalnych dni i pierwszych odkryć. Pokazuj opis osiągnięcia. Usuń presję codziennych serii. Mapa musi mieć wersję listową i duże elementy sterowania. Zmierz koszt renderowania w profile na prawdziwym urządzeniu.
- U09. Wersjonowany eksport zawiera ID obszaru i wersji, spacery, dopasowane odcinki i ustawienia. Ostrzegaj przed wrażliwością pliku. Pomijaj punkty surowe. Przy braku właściwej mapy zachowaj historię i zaproponuj właściwy pakiet. Testuj uszkodzony import, odtwarzanie po aktualizacji i podwójny import.
- U10. Przejdź WARSZTAT.md. Zrzuty wyłącznie na sztucznym grafie lub publicznym obszarze bez prywatnej historii. W repozytorium opisz sposób liczenia, ograniczenia i instrukcję odtworzenia pakietu. Publikuj tylko sprawdzoną betę z tym samym certyfikatem.
