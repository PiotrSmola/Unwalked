# Unwalked

Zaplanuj spacer z powrotem do punktu startu i zobacz, ile nowych ulic odkryjesz po drodze. Unwalked działa offline na Androidzie 7.0 i nowszym. Zawiera mapę treningową i centrum Rzeszowa. Interfejs jest dostępny po polsku i angielsku.

<p>
  <img src="docs/screenshots/rzeszow-dark.png" width="270" alt="Dwie propozycje spaceru od Rynku w Rzeszowie w trybie ciemnym">
  <img src="docs/screenshots/rzeszow-light.png" width="270" alt="Ta sama mapa z jasnym tłem i podświetloną trasą">
</p>

Dane mapy © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). [Baza pochodna](assets/rzeszow/graph.json) · [Źródło, zakres i sposób przetwarzania](assets/rzeszow/README.md)

## Pierwszy spacer

1. Na mapie treningowej wybierz **Pętlę A** i **Symuluj spacer**. Podsumowanie pokazuje 1 400 nowych metrów. Po zapisaniu pokrycie rośnie z 59,1% do 90,9%. Kolejne przejście tej samej pętli daje 0 nowych metrów.
2. Dotknij nazwy mapy i wybierz **Rzeszów · Centrum**. Historia każdej mapy jest osobna. Przytrzymaj mapę, aby przenieść start. Dotknięcie odcinka pokazuje jego szczegóły i pozwala wykluczyć go z planowania.
3. Ustaw dystans od 300 m do 10 km. Planer szuka pętli w granicach ±10% celu i preferuje nowe odcinki. Przy braku trasy zmień start lub dystans. Na miejscu sprawdzaj znaki i dostępność przejść.
4. **Zacznij spacer** włącza nagrywanie po uzyskaniu zgody na dokładną lokalizację. Pauza, wznowienie i zakończenie są dostępne w aplikacji oraz w powiadomieniu, jeśli jest włączone.
5. Obejrzyj wynik i zapisz spacer lub odrzuć szkic. W **Historii** można usunąć zapis. **Odkrycia** pokazują cel tygodniowy i odznaki.

<p>
  <img src="docs/screenshots/demo.png" width="230" alt="Przykładowe pętle na fikcyjnej mapie">
  <img src="docs/screenshots/summary.png" width="230" alt="Podsumowanie przykładowego spaceru przed zapisem">
</p>

## Kolekcja 20 odznak

Otwórz **Odkrycia** i dotknij odznaki, żeby zobaczyć warunek oraz postęp. Wybierz **Przypnij na mapie**, aby pokazać samą odznakę obok nazwy aplikacji. Na wąskim ekranie odznaki pojawią się w osobnym rzędzie. Gdy wszystkie cztery miejsca są zajęte, dotknij odznaki do zastąpienia. Aby zwolnić miejsce, dotknij odznaki na ekranie mapy i wybierz **Odepnij odznakę**.

<p>
  <img src="docs/screenshots/achievements.png" width="230" alt="Odznaki zdobyte i zablokowane na mapie treningowej">
  <img src="docs/screenshots/pinned.png" width="230" alt="Cztery odznaki na ekranie mapy">
  <img src="docs/screenshots/replace.png" width="230" alt="Wybór odznaki do zastąpienia">
</p>

Dystans spacerów obejmuje znane drogi. Do odkryć zalicza się tylko nowe odcinki. Odznaki za regularność można zdobywać z przerwami. Po usunięciu spaceru aplikacja przelicza osiągnięcia. Odznaka, której warunku już nie spełniasz, znika z mapy.

Każda mapa ma własną kolekcję. Na treningowej od początku odkryte jest 59,1% sieci, więc odznaki za 25% i 50% są już dostępne. W Rzeszowie zaczynasz od zera. Wcześniejsze zapisy spacerów zaliczają się do osiągnięć po aktualizacji. Kopia JSON zachowuje wybór i kolejność przypięć.

[Zobacz wszystkie ilustracje](docs/screenshots/badges.png)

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
