# Unwalked • od pustego katalogu po aktualizowalne APK

[Stan wersji](STATUS.md) · [Plan testów](PLAN.md) · [Założenia techniczne](REALIZACJA.md)

## 1. Budżet 0 zł

- Docelowo prywatne użycie na Androidzie i opcjonalnie darmowy APK do portfolio. Bez płatnych usług, własnego hostingu, baz w chmurze, płatnej telemetrii, konta sklepowego, kart płatniczych, wersji próbnych ani automatycznego naliczania kosztów.
- Wszystkie kontrole, generowanie kodu, podpisywanie i budowanie są lokalne. Projekt można tworzyć w bezpłatnym edytorze z darmowym SDK. Zakładamy posiadany komputer, telefon i łącze.
- Wariant lokalny jest kompletny. Publiczne repozytorium i darmowe GitHub Releases są opcjonalne. Projekt nie wymaga GitHub Actions. Jeżeli później włączysz CI, sprawdź warunki konta, standardowy bezpłatny runner dla publicznych projektów i brak płatnego magazynowania. Nie używaj większych maszyn, płatnego LFS ani płatnego hostingu. Kontrole może wykonywać `bash tool/check.sh` także przed PR.
- Do biblioteki lub zbioru danych zapisz: nazwa, wersja, oryginalny adres, licencja, wymagane noty, opłaty i data przeglądu. Sprawdzaj też zależności pośrednie. Niejasne prawo do użycia oznacza odłożenie danego materiału, inne prace wykonuj dalej. Przed rozpowszechnianiem sprawdź także nazwę roboczą i ikonę. Ikona aplikacji znajduje się w `android/app/src/main/res/drawable/app_icon.xml`.
- Nie podawaj publicznie kluczy, tokenów, haseł ani prywatnych danych. Używaj syntetycznych próbek do zrzutów i testów. W aplikacji zapewnij dostęp do wymaganych licencji przez showLicensePage oraz osobne noty o źródłach danych.

## 2. Środowisko, które zostało sprawdzone

Poniższe polecenia są dla powłoki Bash w Linuksie lub WSL z SDK zainstalowanym w tym samym systemie. Flutter 3.50.3, Dart 3.14.3 dostarczany z Flutterem, pełne JDK 21, Android SDK 36, Build Tools 36.0.0, NDK 28.2.13676358 i platform-tools. Minimalna wersja Androida to API 24. Wersje Gradle i AGP bierz z plików projektu. Nie instaluj dodatkowego globalnego Gradle.

1. Zainstaluj Git, darmowy Flutter SDK i Android Studio lub Android Command-line Tools. Oficjalne instrukcje na końcu. W SDK Manager doinstaluj wymienione platformy i narzędzia. Konfiguracja SDK i akceptacja licencji przez właściciela są jednorazowe.
2. Ustaw `JAVA_HOME` na katalog z `bin/javac`, `ANDROID_HOME` na rzeczywisty SDK, a katalog bin Fluttera dodaj do PATH. Przykład dla zainstalowanych narzędzi, po dostosowaniu lokalizacji:

```bash
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$HOME/flutter/bin:$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/build-tools/36.0.0:$PATH"
flutter --version
dart --version
java -version
javac -version
command -v adb apksigner aapt keytool sha256sum
flutter doctor -v
flutter devices
```

3. Gdy w środowisku roboczym katalog domowy jest tylko do odczytu, wskaż zapisowalny katalog na cache poza repozytorium. Użyj istniejącego SDK i cache, jeżeli są gotowe. Nie kopiuj katalogów konkretnych maszyn do projektu.

```bash
CACHE_BASE="$PWD/../.mobile-cache-unwalked"
mkdir -p "$CACHE_BASE"/{android,gradle,pub,config,cache}
export ANDROID_USER_HOME="$CACHE_BASE/android"
export GRADLE_USER_HOME="$CACHE_BASE/gradle"
export PUB_CACHE="$CACHE_BASE/pub"
export XDG_CONFIG_HOME="$CACHE_BASE/config"
export XDG_CACHE_HOME="$CACHE_BASE/cache"
```

4. Brak emulatora w chmurze nie blokuje testów widżetów ani budowy APK. Rzeczywiste zachowanie systemu, sprzętu, zużycie baterii oraz aktualizację sprawdź na telefonie przed deklaracją gotowości. W razie potrzeby darmowy emulator uruchom lokalnie.

## 3. Pierwsze uruchomienie

Pracuj w folderze z `pubspec.yaml`. Identyfikator aplikacji to `pl.piotrsmola.unwalked`. Po pierwszym wydaniu nie zmieniaj identyfikatora.

```bash
bash tool/check.sh
flutter run
# Zakończ uruchomienie klawiszem q. Potem opcjonalny lokalny podgląd release.
flutter build apk --release --no-pub
```

Bez podłączonego urządzenia pomiń `flutter run`. Pierwsze pobranie zależności i budowa wymagają internetu. Gdy cache jest już pełny, można użyć `flutter pub get --offline --enforce-lockfile`. Podgląd bez zmiennych podpisu używa lokalnego klucza debug. Nie rozpowszechniaj go jako aktualizowalnej bety. Wynik leży w `build/app/outputs/flutter-apk/app-release.apk`.

## 4. Struktura projektu

| Miejsce | Zawartość |
|---|---|
| `lib/main.dart`, `lib/app.dart` | Uruchomienie, baza SQLite, Riverpod, motyw, lokalizacja i katalog map |
| `lib/domain/` | Geometria, walidacja grafu, planowanie pętli i dopasowanie pomiarów |
| `lib/core/` | Drift, historia, kopie i kanały platformowe |
| `lib/ui/` | Ekrany, planowanie, ustawienia, motywy i rysowanie mapy |
| `lib/l10n/` | Teksty PL i EN, generowane klasy Strings |
| `android/app/src/main/` | Manifest, ikona, usługa lokalizacji, dziennik szkicu i wybór plików |
| `assets/rzeszow/`, `tool/map_pack/` | Dane OSM, licencja, narzędzie do budowania grafu i jego testy |
| `test/` | Testy domeny, zapisu, próbek oraz interfejsu |

Baza Drift w wersji 1 działa w osobnym izolacie. Android przekazuje ścieżkę do katalogu `noBackupFilesDir`. Zmiana schematu wymaga jawnej migracji i testu zachowania historii. Dokładne wersje bibliotek zawiera `pubspec.lock`. Po zmianach zależności sprawdź różnice w tym pliku i uruchom `bash tool/check.sh`.

Testy konwertera wymagają Pythona 3.11+ z pakietem `osmium==4.4.0`. Z katalogu głównego uruchom `python -m unittest discover -s tool/map_pack`. Do normalnej kompilacji wystarczą gotowe dane w repozytorium.

## 5. Jeden etap pracy

1. Sprawdź bieżący branch, stan roboczy, ostatnie zmiany i aktywne zadanie. Gdy katalog jest czysty i aktualizujesz main, wykonaj `git pull --ff-only`. Nie kasuj cudzych zmian. Przy wznawianiu istniejącej gałęzi kontynuuj w niej.
2. Dopisz wymaganie do PLAN.md przed implementacją. Ustal 2–5 warunków odbioru. Przykładowa gałąź `feat/U01-first-flow`. Jedna logiczna zmiana na PR.
3. Napisz najmniejszy test zachowania. Zaimplementuj regułę, źródło danych i widok. Uruchom test dotyczący zmiany. Przed integracją sformatuj zmienione własne pliki i uruchom `bash tool/check.sh`. Skrypt pobiera przypięte zależności, generuje lokalizacje i opcjonalnie Drift, sprawdza format, analizę i testy.
4. Przejrzyj `git diff --check` i właściwy diff. Sprawdź scenariusz negatywny, utratę danych, cofnięcie, PL/EN, długi tekst, jasny i ciemny motyw oraz prywatność. Dla zmian wizualnych przygotuj zrzuty, również na małym ekranie i przy 200% tekstu. Widoki przygotowuj na sztucznych danych. Unikaj efektów utrudniających odczyt.
5. Uaktualnij STATUS.md i oznacz zakończony etap w PLAN.md. W Git umieszczaj źródła, testy, noty i lockfile. Nie dodawaj build, .dart_tool, prywatnych plików, kluczy ani wygenerowanych *.g.dart. Użyj jawnego wyboru plików. Sprawdź `git diff --cached --stat` i `git diff --cached --check`.
6. Opisz zmianę krótkim angielskim commitem. Jeżeli ustalono pracę na GitHubie, wypchnij gałąź i otwórz PR z zakresem, testami, ograniczeniami i zrzutami. Gdy kontrole przejdą i masz zgodę na integrację, scal PR. W razie braku GitHuba projekt działa z lokalnym Git. Bez force push i przepisywania opublikowanej historii.
7. README ma opisywać istniejące funkcje. Na początku umieść link do najnowszego faktycznie dostępnego APK i sumy po publikacji. Wcześniej pozostaw uczciwą informację o braku wydania. Nie używaj /releases/latest jako jedynego linku do wersji oznaczonej pre-release.

## 6. Klucz aktualizacji i wydanie 0 zł

Dla własnych podglądów wystarczy lokalne APK trybu release podpisane debug. Dla kolejnych instalacji u testerów używaj jednego stałego, samodzielnie wygenerowanego klucza na projekt. To usuwa ryzyko zmiany certyfikatu przy każdej nowej maszynie. Nie jest wymagany płatny certyfikat. Klucz testowej weryfikacji paczki nie jest dołączony. Własny klucz generuje właściciel lokalnie, poza repozytorium.

**Raz na projekt** na prywatnym komputerze z JDK 21. Ustaw silne hasło przy pytaniu keytool. Przechowuj plik i hasło w osobnych bezpiecznych kopiach. Jeżeli plik już istnieje, skorzystaj z dotychczasowego klucza.

```bash
umask 077
mkdir -p "$HOME/.android-keys"
export APP_KEYSTORE="$HOME/.android-keys/unwalked.p12"
if [ ! -e "$APP_KEYSTORE" ]; then
  keytool -genkeypair -storetype PKCS12 -keyalg RSA -keysize 3072 \
    -validity 10000 -alias beta -keystore "$APP_KEYSTORE"
fi
```

**Przed każdym wydaniem** zwiększ wersję w pubspec.yaml, np. `0.1.0-beta.1+2`, potem `0.1.0-beta.2+3`, potem `0.1.1-beta.1+4`. Zawsze zwiększaj liczbę po plusie. Numer 0.0.1+1 jest wyłącznie startowy. Sprawdź istniejące tagi i wersję ostatniego wydania. Uzupełnij `docs/release-notes.md`. Test aktualizacji wymaga tej samej tożsamości podpisu i tego samego applicationId.

```bash
export APP_KEYSTORE="$HOME/.android-keys/unwalked.p12"
(
  read -r -s -p "Hasło lokalnego klucza: " APP_KEY_PASSWORD
  echo
  export APP_KEY_PASSWORD
  bash tool/package.sh
)
```

Skrypt nie publikuje. Kończy się błędem bez klucza i poprawnej numeracji beta. Sprawdza certyfikat wyjściowego APK względem keystore, nazwę wersji, versionCode i sumę SHA-256. Porównaj odcisk certyfikatu z poprzednim wydaniem. Dla testu najpierw zainstaluj poprzednią betę, wpisz przykładowe dane, potem użyj `adb install -r` z faktyczną ścieżką nowego APK. Nie odinstalowuj starej wersji automatycznie. Jeśli Android odrzuca podpis, wstrzymaj wydanie i sprawdź źródło klucza.

**Opcjonalna publikacja przez właściciela** po udanej próbie aktualizacji i integracji na main. Kroki dotyczą konta wydawcy, nie kont użytkowników aplikacji. Wymagają GitHub CLI z dostępem do właściwego repozytorium. Nie publikuj dema startowego. Jeśli istnieje automatyzacja wydania z tagu, wybierz jeden mechanizm, aby nie dublować publikacji.

```bash
set -e
git switch main
git pull --ff-only
test -z "$(git status --porcelain)"
test "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)"
value=$(awk '/^version:/{print $2; exit}' pubspec.yaml)
tag="v${value%+*}"
apk="unwalked-$tag.apk"
test -s docs/release-notes.md
(cd artifacts && sha256sum --check "$apk.sha256")
gh repo view --json nameWithOwner
git log -1 --oneline
```

Sprawdź, czy repozytorium i commit odpowiadają przetestowanemu wydaniu. Jeśli main zmienił się po budowie, zbuduj ponownie. Z tego samego katalogu i w tej samej powłoce po potwierdzeniu zakresu publikacji:

```bash
git tag -a "$tag" -m "Unwalked ${tag#v}" HEAD
git push origin "refs/tags/$tag"
gh release create "$tag" "artifacts/$apk" "artifacts/$apk.sha256" \
  --verify-tag --prerelease --title "Unwalked ${tag#v}" \
  --notes-file docs/release-notes.md
gh release view "$tag" --json url,assets
```

Jeżeli ręczne polecenie zatrzyma się po wysłaniu tagu, najpierw sprawdź zdalny tag i status wydania. Napraw pominięty krok bez przesuwania tagu. Pobierz opublikowany plik z linku w README do świeżego katalogu i ponownie zweryfikuj sumę oraz podpis.

## 7. Najczęstsze problemy

| Objaw | Co sprawdzić w pierwszej kolejności |
|---|---|
| JAVA_COMPILER, brak javac | Wskaż pełne JDK 21, potwierdź wersję przez flutter doctor -v. Sama Java Runtime nie wystarcza. |
| Read-only .android | ANDROID_USER_HOME i GRADLE_USER_HOME do zapisywalnego katalogu poza repo. |
| Brak strings.dart | flutter pub get oraz flutter gen-l10n. Sprawdź ARB i l10n.yaml. |
| Brak *.g.dart | Po dodaniu Drift uruchom dart run build_runner build. Nie zmieniaj ręcznie generatorów. |
| Konflikt analyzer i drift_dev | Odczytaj ograniczenia wersji. Bazowy drift_dev 2.28.3 wymaga analyzer poniżej 9. Nie stosuj losowego dependency_overrides. |
| Test widżetu czeka na zasób | Przygotuj dane przed pumpWidget, użyj małego fixture synchronicznego w teście lub tester.runAsync dla I/O. |
| Test nie kończy animacji | Zamiast nieograniczonego czekania użyj pump z czasem i sprawdź konkretny stan. |
| Zmiana natywna nie działa | Pełny restart i nowy build. Sprawdź manifest wydania i nazwy kanałów. |
| Brak SDK lub odcięte repo paczek | Sprawdź PATH, dostęp do pub.dev, Google Maven i Gradle. Korzystaj z lokalnego cache przy dostępnych zgodnych wersjach. Nie czyść cache w ciemno. |
| Telefon odrzuca aktualizację | Odcisk certyfikatu, versionCode i applicationId. Przed usunięciem jakichkolwiek danych zweryfikuj kopię. |

## Źródła techniczne

- [Instalacja Fluttera](https://docs.flutter.dev/install) i [wydania Android](https://docs.flutter.dev/deployment/android)
- [Tożsamość podpisu Androida](https://developer.android.com/studio/publish/app-signing)
- [GitHub Releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases)
- [Zasady rozliczeń GitHub Actions](https://docs.github.com/en/billing/concepts/product-billing/github-actions)
- [Dostępność we Flutterze](https://docs.flutter.dev/ui/accessibility)
