# Unwalked · 0.1.0-beta.3+4

Android 7.0+ · stan na 14 grudnia 2026 · lokalna wersja testowa

- Dostępne są mapa treningowa i centrum Rzeszowa z 8 258 odcinkami o łącznej długości 137,9 km. Planowanie, historia i odkrycia działają offline.
- Odkrycia zawierają 20 ilustrowanych odznak. Każda ma własną paletę, grafitowy kontur i białe refleksy. Można je filtrować, wyświetlić warunki, przypiąć do czterech na ekranie mapy i wymienić pojedynczą odznakę. Wybór trafia do kopii zapasowej. Zachowano schemat SQLite w wersji 1.
- Nagrywanie uruchamiane przez użytkownika ma pauzę, powiadomienie, odzyskiwanie szkicu i podgląd przed zapisem. Historia i kopia JSON zawierają dopasowane odcinki oraz statystyki. Szkic z pomiarami jest usuwany po zapisie lub odrzuceniu.
- `bash tool/check.sh` zakończył się pomyślnie. Analiza bez uwag, 27 testów Fluttera. Generator Drift ostrzega o starszej wersji pakietu analyzer. Dwa testy konwertera OSM przeszły w Pythonie.
- Ręcznie sprawdzono interfejs Fluttera w Chromium z testową bazą SQLite. Próby objęły filtrowanie odznak, wypełnienie czterech miejsc, podmianę, restart i oddzielne kolekcje dla obu map. Sprawdzono też wybór map i pętli, powiększanie, przesuwanie, wybór ulicy, formularz dystansu, zapis, ponowne przejście, usunięcie, zmianę języka i motywu oraz ekrany 320 × 640, 393 × 852 i obrót do 760 × 360. Testy widżetów obejmują powiększenie tekstu do 200% w PL i EN.
- Zbudowano lokalne APK trybu release i sprawdzono podpis testowy, wersję, uprawnienia, sumy SHA-256 APK i mapy. Brak publicznego wydania.

## Pozostałe próby na urządzeniu

1. **U04–U06**. Po `bash tool/check.sh` uruchomić `flutter run --profile` na telefonie. Zweryfikować 20 miejsc w Rzeszowie, nagrywanie przez 30 minut z połową czasu przy zablokowanym ekranie, odmowę i cofnięcie zgody oraz powrót do szkicu po utracie procesu. Porównać wyniki pięciu tras i zużycie baterii.
2. **U08–U10**. Sprawdzić TalkBack, płynność mapy, systemowy wybór pliku i odtworzenie kopii. Przed publikacją zweryfikować aktualizację z zachowaniem historii oraz stały podpis wydawcy.
