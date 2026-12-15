# Unwalked

Zaplanuj spacer z powrotem do punktu startu i zobacz, ile nowych ulic odkryjesz po drodze. Unwalked działa offline na Androidzie 7.0 i nowszym. Zawiera mapę treningową oraz wycinki centrów wszystkich 18 miast wojewódzkich. Interfejs jest dostępny po polsku i angielsku.

<p>
  <img src="docs/screenshots/rzeszow-pin.png" width="270" alt="Rzeszów w trybie ciemnym z odznaką Mostu Mazowieckiego">
  <img src="docs/screenshots/gaps.png" width="270" alt="Domykanie okolicy na jasnej mapie treningowej">
</p>

Dane mapy © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). [Bazy pochodne, źródła i zakres map](assets/cities/README.md)

## Pierwszy spacer

1. Na mapie treningowej wybierz **Pętlę A** i **Symuluj spacer**. Podsumowanie pokazuje 1 400 nowych metrów. Po zapisaniu pokrycie rośnie z 59,1% do 90,9%. Kolejne przejście tej samej pętli daje 0 nowych metrów.
2. Dotknij nazwy mapy i wybierz **Rzeszów · Centrum**. Historia każdej mapy jest osobna. Przytrzymaj mapę, aby przenieść start. Dotknięcie odcinka pokazuje jego szczegóły i pozwala wykluczyć go z planowania.
3. Ustaw dystans od 300 m do 10 km. Planer szuka pętli w granicach ±10% celu i preferuje nowe odcinki. Przy braku trasy zmień start lub dystans. Na miejscu sprawdzaj znaki i dostępność przejść.
4. **Zacznij spacer** włącza nagrywanie po uzyskaniu zgody na dokładną lokalizację. Pauza, wznowienie i zakończenie są dostępne w aplikacji oraz w powiadomieniu, jeśli jest włączone.
5. Obejrzyj wynik i zapisz spacer lub odrzuć szkic. W **Historii** można usunąć zapis. **Odkrycia** pokazują cel tygodniowy i odznaki.

## Odkrywanie okolicy

**Domknij okolicę** na dole mapy szuka bliskich nieodkrytych odcinków. Wybrany dystans stanowi górną granicę całego spaceru z powrotem do startu. Plan może prowadzić do końca ślepej uliczki i z powrotem. Gdy zabraknie dostępnych odcinków w tym zasięgu, zwiększ dystans lub przesuń start.

**Wracaj inną drogą** znajdziesz na ekranie aktywnego spaceru GPS pod mapą. Celem jest pierwszy wiarygodny pomiar z tego spaceru. Planer stara się ominąć przebyte odcinki, a gdy wybór jest ograniczony, może zaproponować powrót tą samą drogą. Widać długość trasy, nowe metry oraz część wspólną. Po zejściu z trasy użyj przycisku ponownego przeliczenia. Wyłączenie trasy powrotnej pozostawia nagrywanie włączone.

<p>
  <img src="docs/screenshots/gps.png" width="230" alt="Bieżąca pozycja GPS poza zaplanowaną pętlą">
  <img src="docs/screenshots/return.png" width="230" alt="Trasa powrotna z nowymi odcinkami">
</p>

## Historia i postęp

- **Mapa w czasie** pozwala prześledzić odkrycia od stanu początkowego, krok po kroku, suwakiem lub przez odtwarzanie kolejnych spacerów.
- **Heatmapa** pokazuje, ile razy przeszedłeś dany odcinek do wybranego momentu. Dotknij ulicy, by sprawdzić liczbę przejść i datę odkrycia. Oba widoki otworzysz w Historii i ikoną warstw na mapie.
- **Podsumowania** w Historii pokazują dystans, nowe odcinki, aktywne dni, czas, najdłuższy spacer i zdobyte odznaki. Dotknij słupka w rocznym wykresie lub nazwy miesiąca, aby przejrzeć poszczególne dni. Spacer przypisujemy do lokalnej daty rozpoczęcia.
- **Poziom odkrywcy** w Odkryciach rośnie osobno na każdej mapie. Każde 10 m odkrytych ulic daje 1 XP, a każde 100 m spaceru kolejne 1 XP. Cząstkowy dystans przechodzi na kolejny spacer. Poziom 2 wymaga 100 XP, poziom 3 wymaga 300 XP.

<p>
  <img src="docs/screenshots/timeline.png" width="230" alt="Stan mapy po jedenastu spacerach">
  <img src="docs/screenshots/heat.png" width="230" alt="Pięć kolorów częstości przejść na mapie">
  <img src="docs/screenshots/year.png" width="230" alt="Wykres roczny i zdobyte odznaki">
</p>

Zrzuty z Rzeszowa pokazują symulację GPS i przykładową historię 27 spacerów. Nowa instalacja zaczyna z pustą historią.

## 20 odznak klasycznych i 18 regionalnych

**Regionalne** zdobywasz po odkryciu 25 różnych odcinków w danym mieście. Możesz zebrać je podczas kilku spacerów. Powtórki podbijają licznik przejść na heatmapie. Każde miasto ma własny motyw. Dotknij odznaki innego miasta, by otworzyć jego mapę.

![Ilustrowane odznaki dla wszystkich miast wojewódzkich](docs/screenshots/cities.png)

Otwórz **Odkrycia** i dotknij odznaki, żeby zobaczyć warunek oraz postęp. Wybierz **Przypnij na mapie**, aby pokazać samą odznakę obok nazwy aplikacji. Na wąskim ekranie odznaki pojawią się w osobnym rzędzie. Gdy wszystkie cztery miejsca są zajęte, dotknij odznaki do zastąpienia. Aby zwolnić miejsce, dotknij odznaki na ekranie mapy i wybierz **Odepnij odznakę**.

<p>
  <img src="docs/screenshots/level.png" width="230" alt="Poziom odkrywcy i odznaki klasyczne">
  <img src="docs/screenshots/region.png" width="230" alt="Warunek zdobycia odznaki za Rzeszów">
  <img src="docs/screenshots/other-city.png" width="230" alt="Odznaka Rzeszowa w kolekcji na mapie Bydgoszczy">
</p>

Dystans spacerów obejmuje znane drogi. Do odkryć zalicza się tylko nowe odcinki. Odznaki za regularność można zdobywać z przerwami. Po usunięciu spaceru aplikacja przelicza osiągnięcia. Odznaka, której warunku już nie spełniasz, znika z mapy.

Każda mapa ma własne odznaki klasyczne i osobny wybór przypięć. Odznaki regionalne są wspólne dla wszystkich map. Na treningowej od początku odkryte jest 59,1% sieci, więc odznaki za 25% i 50% są już dostępne. Na mapach miast zaczynasz od zera. Wcześniejsze zapisy spacerów zaliczają się do osiągnięć po aktualizacji. Kopia JSON zachowuje wybór i kolejność przypięć.

[Zobacz wszystkie odznaki klasyczne](docs/screenshots/badges.png)

## Dane i prywatność

Aplikacja przechowuje pomiary GPS w prywatnym szkicu do chwili zapisu lub odrzucenia. Po przerwaniu procesu można odzyskać szkic. Historia zawiera identyfikatory dopasowanych odcinków, czas i statystyki. Przerwy sygnału i niejednoznaczne dopasowania mogą obniżyć wynik. Odkryty dystans jest liczony raz dla obu kierunków przejścia.

W ustawieniach można wyeksportować i wczytać kopię JSON. Plik zawiera historię i ustawienia bez surowych współrzędnych GPS. Same odcinki umożliwiają odtworzenie części trasy. Przechowuj kopię w zaufanym miejscu. Import sprawdza sumę kontrolną i nie duplikuje tych samych spacerów.

## Uruchomienie

Użyte wersje to Flutter 3.50.3 z Dartem 3.14.3, JDK 21 i Android SDK 36. Skrypt pobiera przypięte zależności, generuje pliki lokalizacji i bazy Drift, sprawdza formatowanie, uruchamia analizę oraz testy.

```bash
bash tool/check.sh
flutter run
```

Lokalne APK można zbudować poleceniem `flutter build apk --release --no-pub`. Bez skonfigurowanego klucza wydawcy kompilacja korzysta z klucza testowego Androida. Nie ma jeszcze publicznego wydania. Próby terenowe i aktualizacja z zachowaniem danych pozostają do sprawdzenia na telefonie.

[Stan i testy](docs/STATUS.md) · [Plan](docs/PLAN.md) · [Założenia techniczne](docs/REALIZACJA.md) · [Budowa i podpis](docs/WARSZTAT.md) · [Licencja fontu Manrope](assets/fonts/OFL.txt)
