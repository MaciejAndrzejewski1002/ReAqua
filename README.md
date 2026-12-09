# ReAqua

[![CI](https://github.com/MaciejAndrzejewski1002/ReAqua/actions/workflows/ci.yml/badge.svg)](https://github.com/MaciejAndrzejewski1002/ReAqua/actions)

Mała retencja przeciw suszy rolniczej: wtyczka QGIS, narzędzie wiersza poleceń i panel WWW w jednym repozytorium.

ReAqua łączy trzy wcześniejsze wtyczki (Retention Scout, Retention Kriging, Retention Summary) w jedną wtyczkę z menu kontekstowym warstw. Projekt zespołu Hydronauts, rozwinięty z rozwiązania z 11. CASSINI Hackathon, realizowany w ramach przedmiotu Projekt Geoinformatyczny (Politechnika Wrocławska).

## Spis treści według checklisty weryfikacji repozytorium

| Punkt checklisty | Sekcja |
|------------------|--------|
| 1.1 Konfiguracja podstawowa i plik README | [1.1](#11-konfiguracja-podstawowa-i-plik-readme) |
| 1.2 Organizacja plików w repozytorium | [1.2](#12-organizacja-plików-w-repozytorium) |
| 2.1 Organizacja pracy na GitHubie | [2.1](#21-organizacja-pracy-na-githubie) |
| 2.2 Prawidłowe korzystanie z systemu Git | [2.2](#22-prawidłowe-korzystanie-z-systemu-git) |
| 3.1 Czytelność i struktura kodu | [3.1](#31-czytelność-i-struktura-kodu) |
| 3.2 Komentarze i obsługa błędów | [3.2](#32-komentarze-i-obsługa-błędów) |
| 4.1 Konfiguracja środowiska (Docker) | [4.1](#41-konfiguracja-środowiska) |
| 5.1 Testy automatyczne i workflows | [5.1](#51-testy-automatyczne-i-workflows) |
| 6 Prezentacja końcowa | [6](#6-prezentacja-końcowa) |

Pełne mapowanie z oceną każdego podpunktu: [docs/CHECKLISTA.md](docs/CHECKLISTA.md). Instrukcja wdrożenia na GitHub krok po kroku: [docs/INSTRUKCJA_GITHUB.md](docs/INSTRUKCJA_GITHUB.md).

## 1. Struktura repozytorium i dokumentacja

### 1.1 Konfiguracja podstawowa i plik README

#### Cel i problem badawczy

Susza rolnicza zmniejsza plony, a rozproszona retencja (małe zbiorniki o powierzchni ok. 2 ha) może łagodzić jej skutki lokalnie. ReAqua odpowiada na pytania:

1. Gdzie jest susza? Klasyfikacja NDVI i NDMI ze scen Sentinel-2 L2A lub Landsat 8/9.
2. Gdzie zlokalizować zbiorniki? Rozmieszczenie proporcjonalne do powierzchni suszy w strefach, z odległością minimalną.
3. Jaki zasięg ma ich oddziaływanie? Anizotropowy kriging z uwzględnieniem wiatru i gleby oraz ryzyko resztkowe.
4. Ile to kosztuje i co daje? Bilans wodny, scenariusze (niski, bazowy, wysoki) dla roślinności, bioróżnorodności i węgla, przedział kosztów.

Nieścisłości znalezione w oryginalnych wtyczkach i ich poprawki: [docs/ANALIZA_MERYTORYCZNA.md](docs/ANALIZA_MERYTORYCZNA.md). Wyniki liczbowe różnią się od wartości z prezentacji hackathonowej, ponieważ poprawiono błędy metodyczne.

#### Zastosowanie

ReAqua ma dwie ścieżki użycia:
1. **Wtyczka QGIS** dla analityka: analiza sceny, edycja parametrów i wyników bezpośrednio w projekcie GIS.
2. **Usługa w Dockerze** dla osób bez QGIS (urząd gminy, spółka wodna, doradca rolniczy): wgranie pasm satelitarnych przez stronę WWW, analiza na serwerze w tle, pobranie wyników (rastry GeoTIFF, raport HTML, zbiorniki w GeoJSON/CSV). Ten sam kod i te same wersje bibliotek zapewniają powtarzalność wyników.

Wynik odpowiada na pytanie decyzyjne: gdzie zlokalizować zbiorniki małej retencji, żeby łagodzić skutki suszy rolniczej, i ile to będzie kosztować.

#### Wymogi uruchomieniowe

- QGIS 3.22 lub nowszy (wtyczka); w QGIS używany jest wbudowany GDAL.
- Python 3.12+ (wiersz poleceń, panel WWW, testy); zależności w `requirements.txt` z zafiksowanymi wersjami.
- Docker i Docker Compose (opcjonalnie, do uruchomienia bez instalacji bibliotek).

#### Instalacja wtyczki w QGIS

1. Zbuduj paczkę: `python scripts/build_plugin.py` (powstaje `dist/reaqua.zip`).
2. W QGIS: Wtyczki, Zarządzaj wtyczkami, Zainstaluj z pliku ZIP, wskaż `reaqua.zip`.
3. W menu pojawi się pozycja ReAqua, a przycisk na pasku narzędzi uruchomi pełną analizę.

#### Użycie w QGIS

Menu kontekstowe warstwy (prawy przycisk myszy, podmenu ReAqua):

| Warstwa | Polecenie |
|---------|-----------|
| Raster | Pełna analiza ReAqua z tej sceny |
| Raster | Scout: wykryj suszę i zaproponuj zbiorniki |
| Raster | Kriging: użyj jako raster suszy |
| Raster | Raport: użyj jako raster suszy |
| Wektor punktowy | Kriging: użyj jako zbiorniki |
| Wektor punktowy | Raport: użyj jako zbiorniki |

Okno dialogowe wypełnia się danymi z klikniętej warstwy. Obliczenia działają w tle, a wyniki trafiają do projektu jako warstwy: raster suszy, mitygacji, ryzyka resztkowego i punkty zbiorników. Raport HTML otwiera przycisk na pasku komunikatów. Te same polecenia są w menu ReAqua.

Wejście: pasma B03 (opcjonalnie), B04, B08, B11, opcjonalnie SCL i maska gruntów ornych, w jednym metrycznym układzie współrzędnych (np. EPSG:32633). Dla Landsata analogiczne pasma Collection 2 Level 2. Dane przykładowe: `data/sample/`.

#### Wiersz poleceń

```
pip install -r requirements.txt
export PYTHONPATH=src
python -m reaqua demo --out output --db output/reaqua.gpkg
python -m reaqua run --folder dane/scena --steps scout,kriging,report --out output
python -m reaqua serve --db output/reaqua.gpkg
python -m reaqua submit --folder dane/scena --inbox inbox --label "Gmina X"
python -m reaqua worker --inbox inbox --output output --db output/reaqua.gpkg --once
python -m reaqua export --db output/reaqua.gpkg --format geojson --output zbiorniki.geojson
python -m reaqua params
```

Parametry zmienia się opcją `--set klucz=wartość` (lista: `python -m reaqua params`).

### 1.2 Organizacja plików w repozytorium

- **Struktura katalogów:**

```
ReAqua/
  src/reaqua/          kod wtyczki, rdzeń obliczeniowy, baza danych, panel WWW, CLI
    core/              algorytmy niezależne od QGIS
    db/                zapis wyników do GeoPackage
    web/               Flask: panel i API
    gui/               część QGIS: okna, zadania w tle, menu kontekstowe
  data/sample/         syntetyczna scena demonstracyjna (840 KB)
  tests/               testy pytest
  docs/                analiza, metodologia, architektura, Docker, harmonogram, checklista
  scripts/             budowa paczki wtyczki, generator danych i ikony
  .github/workflows/   CI (GitHub Actions)
  Dockerfile
  docker-compose.yml
  requirements.txt
  README.md
```

## 2. Zarządzanie pracą i historia zmian

### 2.1 Organizacja pracy na GitHubie

- **Tablica Kanban (GitHub Projects):** kolumny Todo, In Progress, Done; lista zadań w [docs/HARMONOGRAM.md](docs/HARMONOGRAM.md). 
[https://docs.google.com/spreadsheets/d/1a3f9ZO246iffkFOWe0fmGDRoif98CdD8/edit?usp=sharing&ouid=101609210835080936620&rtpof=true&sd=true]
- **Przypisanie zadań (Assignees):** wykonawcy w tabeli zadań w linku powyżej.
- **Aktualność harmonogramu:** zadania przesuwane na tablicy w miarę postępu prac.
- **Harmonogram projektu (wykres Gantta):** link powyżej.

### 2.2 Prawidłowe korzystanie z systemu Git

OPISANO W EXCELU

## 3. Jakość kodu i dobra praktyka (Clean Code)

Sprawdzono poprzez specjalistę z zewnątrz

## 4. Konteneryzacja i środowisko (Docker)

### 4.1 Konfiguracja środowiska

- **`requirements.txt`:** kompletna lista bibliotek z wersjami; `requirements-dev.txt` dodaje narzędzia testowe.
- **`Dockerfile`** (katalog główny): obraz bazowy `python:3.13-slim`, katalog roboczy `/app`, kopiowanie plików, komenda startowa `gunicorn`.
- **`docker-compose.yml`** (katalog główny): usługi `seed` (dane demonstracyjne), `worker` (analiza scen w tle) i `web` (panel, API, wgrywanie scen), port 8000, wspólny wolumen `reaqua-data` utrwalający bazę, kolejkę i wyniki.

#### Jak działa Docker

Docker buduje z `Dockerfile` obraz (środowisko z Pythonem i bibliotekami), a `docker-compose.yml` uruchamia z niego trzy kontenery. `seed` wypełnia bazę danymi demonstracyjnymi i się zatrzymuje. `web` przyjmuje wgrane sceny i pokazuje wyniki pod http://localhost:8000. `worker` odbiera sceny z kolejki na wspólnym wolumenie, liczy analizę (Scout, Kriging, Raport) i zapisuje wyniki do bazy. Wtyczka QGIS nie działa w kontenerze; Docker uruchamia ten sam silnik jako usługę.

```
docker compose up --build
```

W panelu, sekcja "Nowa analiza": wgraj pasma (do wypróbowania pliki z `data/sample/`), odczekaj kilka sekund i pobierz wyniki. Po pracy: `docker compose down` (dodaj `-v`, by usunąć dane). Szczegółowy opis architektury, konfiguracji i rozwiązywania problemów: [docs/DOCKER.md](docs/DOCKER.md).

## 5. Testowanie i CI/CD (GitHub Actions)

### 5.1 Testy automatyczne i workflows

- **Workflow CI/CD** (`.github/workflows/ci.yml`): przy każdym `push` na `main` i każdym `pull_request` uruchamia `flake8`, `pytest` (Python 3.12 i 3.13), budowę obrazu Docker z testem uruchomienia oraz budowę paczki wtyczki.
- **Status pipeline'u:** znaczek na górze README i zakładka Actions.

Uruchomienie lokalnie:

```
pip install -r requirements-dev.txt
export PYTHONPATH=src
pytest --cov=reaqua
flake8 src tests scripts
```

## Ograniczenia

Współczynniki wpływu zbiorników, scenariusze roślinności i progi oceny są założeniami roboczymi, niekalibrowanymi pomiarami terenowymi. Pełna lista w [docs/ANALIZA_MERYTORYCZNA.md](docs/ANALIZA_MERYTORYCZNA.md).

## Autorzy

Zespół Hydronauts: Maciej Andrzejewski, Weronika Zator, Kacper Mikołajczyk, Tomasz Szulski.

Licencja: MIT (plik `LICENSE`).
