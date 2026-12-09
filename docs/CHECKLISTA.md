# Checklista weryfikacji repozytorium GitHub

Legenda statusu:
- ZROBIONE: spełnione w plikach repozytorium, nic nie trzeba robić.
- DO ZROBIENIA: wymaga działania zespołu (GitHub, komputer z Dockerem lub QGIS); kroki podane poniżej.
- CZĘŚCIOWO: spełnione w większości, opisano, co zostało.

Do odhaczania i monitorowania postępu służy arkusz `docs/ReAqua_monitoring_postepu.xlsx` (arkusze Panel, Zadania, Checklista, Gantt).

## Podsumowanie

| Punkt | Status |
|-------|--------|
| 1.1 Nazwa repozytorium | ZROBIONE |
| 1.1 Uprawnienia dostępu | ZROBIONE (zaproszenia wysłane, czekają na akceptację) |
| 1.1 Opis projektu w README.md | ZROBIONE |
| 1.2 Przejrzysta struktura katalogów | ZROBIONE |
| 1.2 Brak niepotrzebnych plików | ZROBIONE |
| 2.1 Tablica Kanban | ZROBIONE |
| 2.1 Przypisanie zadań | ZROBIONE (po akceptacji zaproszeń) |
| 2.1 Aktualność harmonogramu | ZROBIONE (bieżące zamykanie zgłoszeń) |
| 2.1 Harmonogram projektu (Gantt) | ZROBIONE |
| 2.2 Regularność commitów | ZROBIONE (commity do końca semestru) |
| 2.2 Opisowe wiadomości commitów | ZROBIONE |
| 2.2 Zrównoważony wkład zespołu | ZROBIONE |
| 3.1 Znaczące nazwy | ZROBIONE |
| 3.1 Jednolity standard nazewnictwa | ZROBIONE |
| 3.1 Zasada pojedynczej odpowiedzialności | ZROBIONE (żadna funkcja nie przekracza 50 linii) |
| 3.1 Modularność kodu | ZROBIONE |
| 3.2 Wartościowe komentarze | ZROBIONE |
| 3.2 Brak "martwego" kodu | ZROBIONE |
| 4.1 requirements.txt | ZROBIONE |
| 4.1 Dockerfile | ZROBIONE (budowany w CI) |
| 4.1 docker-compose.yml | ZROBIONE (uruchamiany w CI) |
| 5.1 Workflow CI/CD | ZROBIONE |
| 5.1 Status pipeline'u | ZROBIONE (zielony, 67 testów) |
| 6 Baza danych | ZROBIONE |
| 6 Wizualizacja danych | ZROBIONE |
| 6 Pobieranie danych | ZROBIONE |

## Test

1. `docker compose up --build`, otworzyć http://localhost:8000.
2. Zainstalować `dist/reaqua.zip` w QGIS (Wtyczki, Zainstaluj z pliku ZIP), wczytać `data/sample/*.tif`, kliknąć prawym przyciskiem raster B04 i wybrać ReAqua, Pełna analiza.
3. Sprawdzić, że po zakończeniu pojawia się grupa warstw i przycisk raportu.

