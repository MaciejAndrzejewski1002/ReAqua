# Uruchomienie projektu ReAqua

Ta instrukcja opisuje wyłącznie uruchomienie. Wybierz jedną z trzech dróg. Najprostsza jest droga A.

| Droga | Do czego | Potrzebujesz |
|-------|----------|--------------|
| A. Docker | panel WWW z wynikami i wgrywaniem scen | Git, Docker Desktop |
| B. Wiersz poleceń | analiza bez Dockera, pliki wynikowe | Git, Python 3.12+ |
| C. Wtyczka QGIS | praca na warstwach w QGIS | QGIS 3.22+ |

## Pobranie projektu

Otwórz terminal (Windows: PowerShell) i wpisz (zamień `NAZWA-KONTA` na nazwę konta, na którym jest repozytorium):

```
git clone https://github.com/NAZWA-KONTA/ReAqua.git
cd ReAqua
```

Alternatywa bez Gita: na stronie repozytorium kliknij zielony przycisk Code, potem Download ZIP, rozpakuj i wejdź do folderu w terminalu.

## A. Docker (panel WWW)

1. Zainstaluj i uruchom Docker Desktop. Poczekaj, aż ikona wieloryba pokaże, że działa.
2. W folderze `ReAqua` wpisz:

```
docker compose up --build
```

3. Pierwsze budowanie trwa kilka minut. Gotowe, gdy w logach widać `Listening at http://0.0.0.0:8000`. Komunikat `seed-1 exited with code 0` jest prawidłowy: ta usługa tylko wypełnia bazę danymi demonstracyjnymi i się kończy.
4. Otwórz w przeglądarce http://localhost:8000. Zobaczysz statystyki, wykres rozmieszczenia i tabelę zbiorników.
5. Pobieranie danych:
   - http://localhost:8000/health (stan usługi)
   - http://localhost:8000/api/reservoirs?format=geojson
   - http://localhost:8000/api/reservoirs?format=csv
   - http://localhost:8000/api/reservoirs?format=json
6. Własna analiza: w panelu, sekcja "Nowa analiza", wgraj pliki z folderu `data/sample/`:
   - czerwone: plik `..._B04_10m.tif`
   - NIR: plik `..._B08_10m.tif`
   - SWIR: plik `..._B11_10m.tif`
   - opcjonalnie zielone: `..._B03_10m.tif`
   - opcjonalnie maska gruntów ornych: `arable_mask.tif`

   Po kilkunastu sekundach pojawi się wynik z linkami do pobrania (GeoTIFF, raport HTML, GeoJSON, CSV).
7. Zatrzymanie: w terminalu `Ctrl+C`, potem:

```
docker compose down
```

Dodaj `-v` (`docker compose down -v`), jeśli chcesz też usunąć zapisane dane.

Najczęstsze problemy:

| Objaw | Co zrobić |
|-------|-----------|
| `failed to connect to the docker API` | Docker Desktop nie jest uruchomiony. Uruchom go i spróbuj ponownie. |
| `port is already allocated` (port 8000) | Inny program używa portu 8000. Zamknij go albo zmień w `docker-compose.yml` wiersz `"8000:8000"` na `"8080:8000"` i wejdź na http://localhost:8080. |
| Strona się nie otwiera od razu | Poczekaj do komunikatu `Listening at` w logach. |

## B. Wiersz poleceń (bez Dockera)

1. Utwórz środowisko i zainstaluj biblioteki:

Windows (PowerShell):
```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
$env:PYTHONPATH="src"
```

Linux lub macOS:
```
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export PYTHONPATH=src
```

Zmienną `PYTHONPATH` trzeba ustawić w każdym nowym oknie terminala.

2. Analiza na danych demonstracyjnych (wszystko się generuje samo):

```
python -m reaqua demo --out output --db output/reaqua.gpkg
```

W folderze `output/` powstaną rastry GeoTIFF, `raport_regionalny.html`, `zbiorniki.geojson`, `zbiorniki.csv`, `metryki.json` i baza `reaqua.gpkg`.

3. Analiza na przykładowej scenie z repozytorium:

```
python -m reaqua run --folder data/sample --steps scout,kriging,report --out output
```

4. Panel WWW na wynikach:

```
python -m reaqua serve --db output/reaqua.gpkg
```

Panel otworzy się pod adresem podanym w terminalu (domyślnie http://localhost:8000). Zatrzymanie: `Ctrl+C`.

5. Eksport zbiorników z bazy:

```
python -m reaqua export --db output/reaqua.gpkg --format geojson --output zbiorniki.geojson
```

6. Lista parametrów, które można zmienić opcją `--set klucz=wartość`:

```
python -m reaqua params
```

7. Kolejka scen (to samo, co robi Docker): dodanie sceny i jej przetworzenie:

```
python -m reaqua submit --folder data/sample --inbox inbox
python -m reaqua worker --inbox inbox --output output --db output/reaqua.gpkg --once
```

## C. Wtyczka QGIS

1. Zdobądź plik `reaqua.zip` jedną z dróg:
   - na GitHubie: zakładka Actions, ostatni zielony przebieg CI, na dole Artifacts, pobierz `reaqua-plugin` i rozpakuj (w środku jest `reaqua.zip`),
   - albo zbuduj go sam (po kroku 1 z drogi B): `python scripts/build_plugin.py`, plik pojawi się w `dist/reaqua.zip`.
2. W QGIS: Wtyczki, Zarządzaj wtyczkami i instaluj, Zainstaluj z pliku ZIP, wskaż `reaqua.zip`, Zainstaluj wtyczkę.
3. W menu głównym pojawi się pozycja ReAqua, a na pasku narzędzi jej przycisk.
4. Wczytaj raster z `data/sample/` (np. plik `..._B04_10m.tif`): Warstwa, Dodaj warstwę, Dodaj warstwę rastrową.
5. Kliknij wczytaną warstwę prawym przyciskiem myszy, wybierz podmenu ReAqua, a w nim "Pełna analiza ReAqua z tej sceny".
6. W oknie sprawdź folder sceny i kliknij Uruchom. Po zakończeniu w projekcie pojawią się warstwy: susza, mitygacja, ryzyko resztkowe i zbiorniki. Raport HTML otworzysz przyciskiem na pasku komunikatów.
7. Bazę z wynikami (`reaqua.gpkg`) otworzysz w QGIS przez Warstwa, Dodaj warstwę, Dodaj warstwę wektorową. Tabele: `runs`, `reservoirs`, `metrics`.

Wtyczka nie jest w oficjalnym repozytorium QGIS, więc nie ma jej w wyszukiwarce wtyczek. Instaluje się ją tylko z pliku ZIP.
