# Unwalked • plan produktu

Masz pół godziny i chcesz wrócić do punktu startu. Wybierz pętlę, która pozwoli Ci poznać jak najwięcej nowych ulic w okolicy.

Pierwszy cel to jeden wiarygodnie zaliczony spacer w znanej okolicy, z telefonem w kieszeni i bez internetu.

**Decyzje.** Unwalked odkrywa piesze odcinki z lokalnej mapy OSM, liczy pokrycie bez duplikatów, zapisuje tylko świadomie włączony spacer i proponuje pętle z powrotem. Użyj danych Geofabrik zgodnie z ODbL. Bez płatnych map, publicznych kafelków offline i zewnętrznego routingu.

**Punkt startowy.** Wybierz pętlę A, a potem B. Obie mają po 2 km. Pierwsza daje 1400 nowych metrów, druga 800. Wynik wynika z zapisanych odcinków fikcyjnej mapy.

**Budżet** — 0 zł dodatkowych usług dla programisty i użytkownika. Android, Flutter, PL/EN, brak płatnego zaplecza. Nazwa robocza, dostępność prawna do weryfikacji.

## Zakres wersji 0.1

- Pierwszy rzeczywisty pakiet obejmuje centrum Rzeszowa. Początek propozycji w okolicy Rynku można przestawić na mapie.
- Dane treningowe mają odrębną historię. Nagranie systemowe jest dostępne tylko na rzeczywistej mapie.
- Prywatna baza Drift i dziennik GPS korzystają z katalogu aplikacji. Kopie JSON przenoszą jedynie ustawienia, identyfikatory odcinków oraz statystyki.
- Weryfikacja terenowa, pomiary baterii i aktualizacja na fizycznym telefonie pozostają osobnymi próbami.

## Jak wygląda jeden spacer

Telefon ma pokazać, gdzie jeszcze nie byłeś, a po powrocie uczciwie policzyć odkryte metry.

### 01   Pierwsze otwarcie

Od razu pokaż mapę przykładową. Wybór obszaru otwiera listę z datą danych, wielkością i źródłem. Bez konta, bez pytania o GPS na ekranie powitalnym. W pierwszej wersji wystarczy jedna rzeczywista okolica i mapa treningowa.

### 02   Mapa i odkrycia

Cztery zakładki to Mapa, Spacer, Historia i Odkrycia. Ustawienia pod ikoną w nagłówku. Rysuj ulice ciągłymi liniami. Stan odkrycia pokazuj kolorem, szerokością linii i opisem na liście. Dotknięcie odcinka pokazuje jego nazwę lub lokalne ID, długość i datę odkrycia.

### 03   W drodze

„Zacznij spacer” prosi o dokładną lokalizację. Pokazuj czas, dystans, jakość sygnału i stan pauzy. Udostępnij duże przyciski Pauza i Zakończ oraz sterowanie w powiadomieniu. Zablokowanie ekranu nie powinno zakończyć zapisu.

### 04   Po powrocie

Podgląd pokaże przebytą trasę, nowe metry, zmianę pokrycia i niepewne fragmenty. Dopiero „Zapisz” aktualizuje postęp. „Odrzuć” usuwa szkic. W historii można później skasować spacer i przeliczyć wyniki.

### 05   Powód, by wrócić

Domyślny cel tygodniowy to 300 m nowych odcinków. Osiągnięcia wynikają z historii danej wersji mapy. Kolekcja zawiera 20 odznak, z których do czterech można przypiąć na ekranie mapy. Wybranie kolejnej odznaki wymaga wskazania miejsca do podmiany.

| Kategoria | Warunki |
|---|---|
| Pierwsze odkrycia | Pierwszy zapis, 300 m nowych odcinków na jednym spacerze, 1 km nowych odcinków łącznie |
| Pora i długość spaceru | 20 minut podczas jednego spaceru, początek od 5:00 do 8:59, początek od 18:00 do 23:59, łącznie 5 godzin aktywnego marszu |
| Regularność | Sobota i niedziela, wszystkie dni tygodnia, 5 i 20 zapisów, 4 tygodnie z aktywnością, 10 różnych dat |
| Dystans | Łącznie 10 km, 25 km i 100 km |
| Pokrycie sieci | 25%, 50%, 75% i 100% długości sieci pieszej |

Tydzień zaczyna się w poniedziałek. Dni i tygodnie mogą być rozdzielone przerwami. Liczy się lokalna data rozpoczęcia spaceru. Usunięcie zapisu lub import historii przelicza osiągnięcia. Odznaki widoczne na mapie zawsze muszą spełniać warunek zdobycia.

### Wygląd

Jasny motyw ma jasne tło i ciemnozieloną trasę. W ciemnym motywie tło jest niemal czarne, karty grafitowe, a kolor trasy przygaszony. Nowe ulice mają ciepły kolor. Wszystkie linie na mapie są ciągłe. Pod mapą lista dostępna dla TalkBack. Sprawdź słoneczny dzień, ciemny motyw i tekst powiększony do 200%.

## Kiedy ulicę można zaliczyć

Odkryte metry są miarą postępu na wybranej sieci pieszej. Przebyty dystans to osobna liczba.

### Co liczymy

Podziel sieć na krótkie, jednoznaczne odcinki pomiędzy skrzyżowaniami i punktami podziału, docelowo ok. 25 m. Ruch w obu kierunkach ma jedno ID pokrycia. Wykorzystaj długości w metrach, dzięki czemu długa ulica waży więcej niż zaułek.

### Które punkty GPS przyjąć

Wartości do sprawdzenia w terenie — dokładność do 20 m, przerwa najwyżej 20 s, wiarygodny ruch pieszy. Po przerwie, skoku, pauzie lub utracie uprawnienia rozpocznij nowy fragment. Nie łącz końców prostą przez budynki.

### Dopasowanie do mapy

Dla kolejnych pomiarów wybierz pobliskie odcinki, używając siatki przestrzennej. Rzutuj punkty w układzie metrycznym. Porównaj odległość, kierunek marszu i dostępne połączenie w grafie. Przy dwóch podobnych wynikach zachowaj stan „niepewny”.

### Próg roboczy

Zalicz odcinek po przejściu np. 80% jego długości w spójnej sekwencji. Zsumuj unię przedziałów przejścia, aby błądzenie w miejscu nie dodawało metrów. Przetestuj krótki łącznik, zawrócenie i dwa chodniki obok siebie.

### Niezmiennik

Postęp = długość unikalnych zaliczonych odcinków / długość całej kwalifikującej się sieci. Nowe metry to różnica zbiorów przed i po zapisie. Gdy sieć jest pusta, pokaż wyjaśnienie. Nie dziel przez zero.

### Testy odniesienia

W przykładzie 13 z 22 krawędzi po 200 m daje 2,6 z 4,4 km. Po pętli A masz 4,0 z 4,4 km, czyli 90,9%. Powtórzenie A daje 0 nowych metrów. Usunięcie tylko jednego z dwóch identycznych spacerów pozostawia 90,9%.

## Jak wybrać ciekawszą pętlę

Najpierw sprawdź, czy droga jest dopuszczona dla pieszych i pozwala wrócić. Wśród poprawnych pętli preferuj największą liczbę nowych metrów.

### 01   Cel i punkt początkowy

W becie wybierz 1, 2, 3 albo 5 km, lub wpisz dystans. Początek ustal gestem na mapie lub z bieżącej pozycji. Pokaż, gdzie trasa łączy się z siecią. Mapa wskazuje przebieg orientacyjny. W terenie obowiązują oznaczenia i lokalne ograniczenia.

### 02   Kandydaci

Wybierz kilkanaście punktów osiągalnych w różnych kierunkach, zwłaszcza w pobliżu nieodkrytych ulic. Połącz start, jeden lub dwa takie punkty i start algorytmem Dijkstry. Używaj nieujemnych kosztów, zwiększaj koszt ponownego użycia tej samej drogi.

### 03   Wybór

Odrzuć trasy bez powrotu, z niedozwolonym wejściem lub poza zakresem ±10% dystansu. Maksymalizuj nowe unikalne metry. Remis rozstrzyga mniejsze powtarzanie odcinków, potem bliższa długość docelowa. Stabilny porządek ID ułatwia testy.

### 04   Wynik i brak wyniku

Pokaż dwie różne propozycje, np. „A · 2 km · 1,4 km nowych” i „B · 2 km · 0,8 km nowych”. Gdy nie ma dobrego powrotu, zaproponuj inny dystans lub start. Nigdy nie domykaj pętli przez prywatny teren.

### 05   Sprawdzenie trasy

Wskazanie na mapie i lista ulic wystarczą. Zmiana planu nie zalicza metrów. Użytkownik może zgłosić zamknięte przejście dla swojej mapy. Pomiń je przy kolejnym wyszukiwaniu.

### Granice pierwszego wydania

Bez nawigacji samochodowej, głosowego prowadzenia, map całego świata, rankingu i automatycznego śledzenia w tle. Algorytm szuka dobrej trasy w ograniczonym czasie, bez obietnicy matematycznego optimum.

## Skąd wziąć mapę za 0 zł

Pakiet okolicy powstaje na komputerze z otwartych danych. Telefon potrafi go narysować i używać bez dostępu do serwera.

### Źródło danych

Pobierz ręcznie właściwy regionalny plik .osm.pbf z Geofabrik. Zapisz datę, adres, sumę SHA-256 i granicę wycinka. Wytnij mały obszar. Do pierwszej próby wystarczy kilka przecznic. Nie umieszczaj całego pliku regionalnego w Git.

### Prawa do mapy

Wyświetl na mapie „© OpenStreetMap contributors” z odnośnikiem do praw autorskich i ODbL 1.0. Oznacz źródło także na publicznych zrzutach z prawdziwymi danymi. Przy publikacji udostępnij oddzielnie używaną pochodną bazę w formie maszynowej na ODbL wraz z informacją o zmianach.

### Warunki techniczne

Nie pobieraj publicznych kafelków tile.openstreetmap.org do pamięci offline. Narysuj własne wektory w CustomPainter. W MVP zrezygnuj z geokodowania, dostęp do mapy zapewni wybór pakietu i punktu startowego.

### Rejestrowanie w Androidzie

Użytkownik uruchamia widoczny spacer. Natywna usługa typu location zapisuje próbki, pokazuje powiadomienie i przestaje działać po zakończeniu. Bez stałego uprawnienia do śledzenia w tle. Brak dokładnej lokalizacji pozostawia dostęp do mapy.

### Dom i prywatność

Surowe próbki tylko w prywatnym szkicu do chwili przetworzenia. Domyślnie zachowaj dopasowane odcinki i statystyki. Usuń szkic po zapisie lub odrzuceniu. Także odcinki mogą ujawnić dom. Do portfolio wyłącznie sztuczne ślady.

### Aktualizacja

Zapis przypisz do pary obszar i wersja. Nową mapę otwieraj oddzielnie. Przenieś postęp wyłącznie dla zgodnych identyfikatorów i geometrii po podglądzie zmian. Stara historia pozostaje czytelna.

## Wersja osobista

- [x] **U01 • Pierwszy widok mapy**

  Narysuj 22 krawędzie na podstawie assets/spacer-demo.json. Dodaj przesuwanie, skalę i legendę.

  **Odbiór.** Dotyk wybiera właściwy odcinek po zmianie skali. Pętla A daje 1400, B 800 m.

- [x] **U02 • Trwały postęp**

  Dodaj Drift, repozytorium i obserwację obszaru. Transakcyjnie zapisuj spacer oraz zbiór jego odcinków.

  **Odbiór.** Restart zachowuje stan, powtórzenie drogi nie zawyża postępu. Usuń spacer i przelicz pokrycie.

- [x] **U03 • Próbki do odtwarzania**

  Zbuduj odtwarzacz sztucznych punktów, indeks przestrzenny i dopasowanie w czystym Darcie.

  **Odbiór.** Przejście równoległą ulicą, przerwa GPS, postój i zawrócenie mają osobne testy.

- [ ] **U04 • Rzeczywista okolica**

  Przygotuj pakiet jednej okolicy, walidator i listę źródeł. Udostępnij jej podgląd bez internetu.

  **Odbiór.** Ręcznie porównaj 20 miejsc z mapą i oznaczeniami w terenie. Wyklucz drogi prywatne i niedostępne.

- [ ] **U05 • Spacer przy wygaszonym ekranie**

  Dodaj natywną usługę lokalizacji, uprawnienia, pauzę, powiadomienie i odzyskiwanie szkicu.

  **Odbiór.** 30 minut na telefonie, w tym 15 z zablokowanym ekranem. Stop kończy lokalizację. Odmowa i cofnięcie zgody nie powodują awarii.

- [ ] **U06 • Pierwsza wersja osobista**

  Połącz nagranie, podgląd, zapis, historię i cofanie. Zmierz jakość na pięciu trasach.

  **Odbiór.** Wykonaj prawdziwy spacer bez sieci. Powtórz go w drugą stronę, wyjaśnij różnice i popraw dopasowanie.

## Beta do portfolio

- [x] **U07 • Generator pętli**

  Przenieś wyszukiwanie do izolatu. Dodaj zakres długości, kandydatów i wynik bez poprawnej trasy.

  **Odbiór.** Na danych demo wybierz A. Dla uszkodzonej sieci nie rysuj skrótu poza grafem.

- [ ] **U08 • Odkrycia i dostępność**

  Dodaj cele, odznaki i podsumowanie tygodnia. Zapewnij tekstową alternatywę mapy i obie wersje językowe.

  **Odbiór.** Testuj 200% tekstu, TalkBack, kontrast, pustą historię i cofnięcie odznaki po skasowaniu spaceru.

- [ ] **U09 • Eksport i aktualizacje**

  Zapisuj wersjonowaną kopię postępów, bez surowych punktów. Dodaj podgląd importu i obsługę drugiej mapy.

  **Odbiór.** Uszkodzona kopia nie zmienia danych. Identyczny import nie dubluje historii.

- [ ] **U10 • Wydanie demonstracyjne**

  Przejdź komplet prób terenowych i wydaj podpisane APK. Opisz licencje, pakiety i ograniczenia lokalizacji.

  **Odbiór.** Zainstaluj aktualizację bez utraty danych. Sprawdź link, SHA-256, podpis, zrzuty i dostępność bazy ODbL.

## Odbiór i prezentacja

### Test terenowy

Przejdź tę samą trasę dwa razy, następnie równoległą ulicę, park z alejkami oraz fragment z przerwą GPS. Porównaj z ręcznym zaznaczeniem. Zachowuj tylko podsumowania i zanonimizowane przypadki testowe.

### Progi do kalibracji

Cel próbny po pierwszych pięciu wyjściach to co najmniej 90% poprawnie rozpoznanej długości i mniej niż 5% fałszywie zaliczonej długości wśród rozpoznanych metrów. Wyniki porównuj dla każdego typu otoczenia. Zmierz też zużycie baterii na godzinę.

### Największe ryzyko

Dwa chodniki i zakręt przy wysokich budynkach łatwo pomylić. Odkładaj niejednoznaczne przejścia do weryfikacji. Jeśli progi są poza zasięgiem, ogranicz pierwszą wersję do ręcznego zatwierdzania wyniku.

### Minuta w portfolio

0–15 s — dwie pętle tej samej długości. 15–35 s — odtworzenie przykładowego spaceru. 35–50 s — przyrost z 59,1% do 90,9%. 50–60 s — powtórka bez podwójnego zaliczenia. Pokaż też test automatyczny.

### Najbliższy krok

Sprawdź na telefonie mapę centrum Rzeszowa, uprawnienia i pomiary podczas spaceru. Otwarte pola oznaczają zadania wymagające dalszych prób lub prac przed publicznym wydaniem. [Aktualny zakres i wyniki](STATUS.md).

## Dokumentacja źródłowa • przegląd 12.12.2026

- [Dane Geofabrik](https://download.geofabrik.de/europe/poland.html)
- [Prawa OSM](https://www.openstreetmap.org/copyright/en)
- [ODbL](https://opendatacommons.org/licenses/odbl/1-0/)
- [Zasady kafelków](https://operations.osmfoundation.org/policies/tiles/)
- [Usługa GPS](https://developer.android.com/develop/background-work/services/fgs/service-types)
- [Uprawnienia](https://developer.android.com/develop/sensors-and-location/location/permissions)
- [Wskazówki dotyczące atrybucji](https://osmfoundation.org/wiki/Licence/Attribution_Guidelines)
- [Geofabrik i warunki korzystania](https://www.geofabrik.de/data/download.html)
- [Powiadomienia Androida](https://developer.android.com/develop/ui/views/notifications/notification-permission)
- [Pliki Androida](https://developer.android.com/training/data-storage/shared/documents-files)

## Dokumenty robocze

[Status](STATUS.md) · [Realizacja](REALIZACJA.md) · [Budowa i wydanie](WARSZTAT.md)
