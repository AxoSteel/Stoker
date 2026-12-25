# Stoker · Kombinat 17

Jednoosobowa strzelanka FPP na Linuksa x86-64. O świcie wchodzisz na teren zamkniętego kombinatu. Borys, handlarz z południowego obozu, zapłaci 1200 żetonów za trzy artefakty. Wybierz trasę, przeszukaj hale i wróć żywy.

![Obóz i brama kombinatu widziane przez gracza](docs/oboz.png)

## Arch Linux

Gotowa paczka zawiera silnik i zasoby. Do gry wystarczy 64-bitowy Linux ze sterownikiem graficznym obsługującym OpenGL 3.3, klawiaturą i myszą. Gra działa lokalnie i nie wymaga konta.

```bash
tar -xzf Stoker-0.1.0-linux-x86_64.tar.gz
cd Stoker-0.1.0
./Stoker.x86_64
```

Jeśli pobierasz źródła z GitHuba, użyj Godot 4 z repozytorium Arch. Projekt został sprawdzony z Godot 4.7.2.

```bash
sudo pacman -S --needed godot git
git clone https://github.com/AxoSteel/Stoker.git
cd Stoker
godot --headless --import
godot --path .
```

### Słabszy komputer

Wybierz **Ustawienia → Jakość grafiki → Niska** w menu głównym lub po naciśnięciu Esc. Na tym profilu gra wyłącza cienie i MSAA, rysuje mniej trawy i skraca zasięg rysowania koron drzew. Skalę obrazu 3D można ustawić niezależnie od interfejsu w zakresie od 50 do 100%. Zmiany zapisują się automatycznie.

| Profil | Obraz 3D | Cienie | Wygładzanie MSAA |
| --- | ---: | --- | --- |
| Niski | 60% | wyłączone | wyłączone |
| Średni, domyślny | 85% | do 52 m | wyłączone |
| Wysoki | 100% | do 88 m | 4× |

Aby wystartować od razu z niską jakością, uruchom `./Stoker.x86_64 -- --low` albo `godot --path . -- --low`.

![Ustawienia grafiki na profilu niskim](docs/grafika.png)

## Pierwsza wyprawa

Weź zapasy ze skrzyni po lewej stronie drogi. Obok płonącej beczki zaczyna się bezpieczny obóz. Za bramą patrolują teren szabrownicy. Liczba przeciwników, miejsca patroli, ich broń i część łupów zmieniają się przy każdej nowej wyprawie.

Otwórz mapę klawiszem **M**. Turkusowe romby oznaczają artefakty, żółty romb wskazuje Borysa. Z ośmiu hal sześć zawiera artefakty. Przebywanie w pobliżu aktywnego artefaktu odbiera zdrowie. Podejdź do niego i naciśnij **E**. Po zabraniu znika też źródło skażenia.

Pierwszy artefakt aktywuje się sam. W plecaku możesz wybrać jeden aktywny efekt. Żar odnawia zdrowie po walce, Szron zmniejsza obrażenia o 30%, a Iskra zwiększa prędkość o 25%. Wróć do stoiska i wybierz **Oddaj trzy**. Po wykonaniu zlecenia możesz dalej eksplorować teren.

### Broń i handel

Każda hala ma skrzynię. Broń możesz też zabrać pokonanym szabrownikom lub kupić u Borysa. Nowo zdobyty model trzeba przeładować klawiszem **R**. Po zmianie broni zawartość magazynka zostaje zachowana.

| Klawisz | Model | Rodzaj | Amunicja | Magazynek | Gdzie szukać |
| --- | --- | --- | --- | ---: | --- |
| 1 | Kruk P9 | Pistolet | 9 mm | 12 | Na starcie |
| 2 | Żbik K4 | Karabin szturmowy | 7,62 mm | 24 | Na starcie i w chłodni |
| 3 | Osa P12 | Ciężki pistolet | 9 mm | 8 | Pompownia |
| 4 | Szerszeń | Pistolet maszynowy | 9 mm | 32 | Warsztat lub stacja |
| 5 | Grom 12 | Strzelba | Śrut 12/70 | 5 | Turbinownia lub magazyn |
| 6 | Ryś R7 | Karabin wyborowy z lunetą | 7,62 mm | 10 | Kotłownia lub laboratorium |

Plecak mieści 26 kg. Zbędny sprzęt można odłożyć i później podnieść. Przed sprzedażą lub odłożeniem ostatniego egzemplarza trzymanej broni wybierz inny model. Naboje z magazynka wrócą do plecaka. W sklepie przyciski pokazują wielkość partii i cenę. Handlarz skupuje też zwoje miedzi i elektronikę.

### Sterowanie

| Klawisz | Działanie |
| --- | --- |
| WASD, Shift | Ruch i bieg |
| Mysz, LPM, PPM | Rozglądanie się, strzał, celowanie |
| 1–6, kółko myszy | Zmiana broni |
| R, H, F | Przeładowanie, apteczka, latarka |
| E | Interakcja, a w oknie łupów zebranie wszystkiego |
| Tab lub I, M | Plecak, mapa |
| Esc, F11 | Pauza lub powrót, pełny ekran |
| F5, F9 | Zapisz, wczytaj |

Gra ma jedno miejsce na **ręczny zapis**. F5 nadpisuje poprzednią wyprawę. Podczas gry możesz też zapisać z menu pauzy. Domyślna lokalizacja to `~/.local/share/godot/app_userdata/Stoker/` lub odpowiedni katalog w `$XDG_DATA_HOME`. Stan wyprawy znajduje się w pliku `wyprawa.sav`, ustawienia w `ustawienia.cfg`.

## Testy i budowanie

Po zaimportowaniu projektu uruchom testy mechanik. Drugi test wymaga działającego wyświetlacza i OpenGL. Zapisuje zrzuty w katalogu danych użytkownika, w podkatalogu `captures`.

```bash
godot --headless --script res://tests/smoke.gd
godot --script res://tests/preview.gd
```

Do eksportu użyj szablonów Linux zgodnych z wersją Godot. Można je zainstalować w edytorze w menedżerze szablonów eksportu. Polecenie `bash tools/package.sh` tworzy paczkę w `build/`.

## Zasoby

Świat, postacie i modele broni powstają z geometrii 3D w Godot. Efekty dźwiękowe wygenerowano za pomocą Sound i przycięto na potrzeby gry. Wiatr jest zapętlony. Kroje Anton, Barlow Condensed i IBM Plex Mono są objęte licencją SIL Open Font License 1.1. Treści licencji są w `assets/fonts`. Eksport zawiera też informacje licencyjne silnika Godot i jego zależności.
