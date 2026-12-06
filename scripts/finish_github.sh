#!/usr/bin/env bash
set -u
OWNER="${OWNER:-MaciejAndrzejewski1002}"
REPO="${REPO:-ReAqua}"
R="${OWNER}/${REPO}"
CLOSE_NOW="${CLOSE_NOW:-T15 T16 T17 T18 T20 T25}"
CLOSE_AFTER_CI="${CLOSE_AFTER_CI:-T14 T23}"
declare -A LOGIN=(
  ["Maciej Andrzejewski"]="MaciejAndrzejewski1002"
  ["Weronika Zator"]="sweeleo"
  ["Kacper Mikołajczyk"]="Krzywyyyyy"
  ["Tomasz Szulski"]="282023-maker"
)

issue_number() {
  gh issue list --repo "$R" --state all --limit 500 --json number,title \
    --jq ".[] | select(.title | startswith(\"$1:\")) | .number" </dev/null | head -n 1
}

close_tasks() {
  local id n
  for id in "$@"; do
    n=$(issue_number "$id")
    [ -z "$n" ] && { echo "brak zgloszenia $id"; continue; }
    gh issue close "$n" --repo "$R" --reason completed </dev/null >/dev/null 2>&1 && echo "zamknieto $id (#$n)" || echo "juz zamkniete: $id (#$n)"
  done
}

wait_for_ci() {
  local sha status conclusion i
  sha=$(git rev-parse HEAD)
  for i in $(seq 1 60); do
    read -r status conclusion < <(gh run list --repo "$R" --branch main --commit "$sha" --limit 1 --json status,conclusion --jq '.[0] | "\(.status) \(.conclusion)"' </dev/null)
    echo "CI: ${status:-brak} ${conclusion:-}"
    [ "${status:-}" = "completed" ] && { [ "$conclusion" = "success" ]; return; }
    sleep 20
  done
  return 1
}

assign_all() {
  local id n person who login
  while IFS=$'\t' read -r id _ _ person _; do
    [ "$id" = "id" ] && continue
    n=$(issue_number "$id")
    [ -z "$n" ] && continue
    if [ "$person" = "Cały zespół" ]; then
      who="Maciej Andrzejewski;Weronika Zator;Kacper Mikołajczyk;Tomasz Szulski"
    else
      who="$person"
    fi
    IFS=';' read -ra people <<< "$who"
    for p in "${people[@]}"; do
      login="${LOGIN[$p]:-}"
      [ -z "$login" ] && continue
      gh issue edit "$n" --repo "$R" --add-assignee "$login" </dev/null >/dev/null 2>&1 \
        && echo "przypisano $id -> $login" || echo "nie mozna przypisac $id -> $login (zaproszenie niezaakceptowane?)"
    done
  done < docs/zadania.tsv
}

git push origin main || exit 1
close_tasks $CLOSE_NOW
if wait_for_ci; then
  echo "CI zielone"
  close_tasks $CLOSE_AFTER_CI
else
  echo "CI nie jest zielone, zgloszenia $CLOSE_AFTER_CI zostaja otwarte"
fi
echo "--- zaproszenia oczekujace:"
gh api "repos/${R}/invitations" --jq '.[].invitee.login' </dev/null
echo "--- wspolpracownicy:"
gh api "repos/${R}/collaborators" --jq '.[].login' </dev/null
assign_all
