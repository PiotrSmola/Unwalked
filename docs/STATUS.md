# Unwalked · 0.1.0-beta.5+6

Android 7.0+ · lokalna wersja testowa

## Język interfejsu

W **Ustawienia → Język** można wybrać **Polski**, **English** lub **Systemowy**. Aplikacja zapamiętuje wybór. Domyślnie korzysta z języka urządzenia, a przy braku obsługiwanego języka wyświetla interfejs po angielsku. Opisy wszystkich 18 odznak regionalnych są dostępne w obu językach. Nazwy miast i ulic zachowują lokalną pisownię.

## Mapy i planowanie

- Aplikacja zawiera mapę treningową i [18 wycinków centrów miast wojewódzkich](../assets/cities/README.md). Pakiet Rzeszowa zachowuje wcześniejszy obszar i identyfikatory odcinków. Przy uruchomieniu aplikacja wczytuje katalog. Pełny graf powstaje po wybraniu miasta. Import weryfikuje powiązane mapy kolejno.
- **Domknij okolicę** wybiera pobliskie nieodkryte odcinki i rezerwuje dystans potrzebny na powrót. Plan uwzględnia wykluczenia i może prowadzić do końca ślepej uliczki oraz z powrotem. Dostępność przejść należy sprawdzać w terenie.
- **Wracaj inną drogą** wykorzystuje pierwszy wiarygodny pomiar GPS oraz bieżącą pozycję. Wymaga dokładności do 20 m i ostatniej lokalizacji sprzed najwyżej 20 sekund. Oba punkty muszą być blisko sieci pieszej. Po zejściu z trasy można przeliczyć powrót. Wyjście z trybu pozostawia nagrywanie włączone.

## Historia i odkrycia

- Suwak i odtwarzanie pokazują pokrycie sieci lub częstość przejść. Kolory heatmapy odpowiadają wartościom 1, 2–3, 4–7, 8–15 i co najmniej 16. Pełne przejście ślepej uliczki w obie strony liczy się dwukrotnie na heatmapie i jednokrotnie przy odkrywaniu.
- Podsumowania miesięczne i roczne pokazują statystyki, wykres oraz zdobyte odznaki. Dla każdej mapy osobno naliczane są poziomy odkrywcy oraz 20 odznak klasycznych. Kolekcja 18 odznak regionalnych jest wspólna. Wybór do czterech przypiętych odznak dla każdej mapy trafia do kopii JSON.
- Historia zawiera dopasowane odcinki i statystyki. Szkic z pomiarami GPS jest usuwany po zapisie lub odrzuceniu spaceru. Po usunięciu zapisu aplikacja przelicza postępy. Zachowano schemat SQLite w wersji 1.

## Weryfikacja

- `bash tool/check.sh` zakończył się pomyślnie. Analiza bez uwag, 45 testów Fluttera. Generator Drift ostrzega o starszej wersji pakietu analyzer. Przeszły też trzy testy konwertera OSM. Sprawdzono sumy kontrolne, planowanie pętli i domykanie okolicy we wszystkich 18 miastach.
- Obie wersje językowe zawierają 216 komunikatów. Testy sprawdzają zgodność kluczy, opisy odznak oraz zmianę języka. Ręcznie sprawdzono przełączenie z polskiego na angielski, zachowanie wyboru po ponownym uruchomieniu, powrót do polskiego i wybór języka systemowego.
- Ręcznie sprawdzono interfejs Fluttera w Chromium z testową bazą SQLite. Próby objęły domykanie mapy treningowej do 100%, wybór miast, podgląd odznak, przypinanie, przejście z odznaki na mapę miasta, oś czasu, heatmapę i wykresy na przykładowej historii 27 spacerów. Sprawdzono szerokości 320 i 393 pikseli oraz obrót do 800 × 390. Testy widżetów obejmują powiększenie tekstu do 200% w PL i EN.
- Na symulowanym sygnale GPS w Rzeszowie sprawdzono kadrowanie mapy, zmianę trasy, pauzę, wznowienie, przeliczenie oraz wyłączenie powrotu. Kanał komunikacji z Androidem sprawdzono w teście z symulowanymi odpowiedziami.

## Pozostałe próby na urządzeniu

1. **U04–U06**. Po `bash tool/check.sh` uruchomić `flutter run --profile` na telefonie. Zweryfikować 20 miejsc w Rzeszowie, nagrywanie przez 30 minut z połową czasu przy zablokowanym ekranie, odmowę i cofnięcie zgody oraz powrót do szkicu po utracie procesu. Sprawdzić powrót po zejściu z planowanej trasy i utracie sygnału GPS. Porównać wyniki pięciu tras i zużycie baterii.
2. **U08–U10**. Sprawdzić TalkBack, płynność mapy, systemowy wybór pliku i odtworzenie kopii. Przed publikacją zweryfikować aktualizację z zachowaniem historii oraz stały podpis wydawcy.
