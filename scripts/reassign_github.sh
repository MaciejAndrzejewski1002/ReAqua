#!/usr/bin/env bash
set -u
OWNER="${OWNER:-MaciejAndrzejewski1002}"
REPO="${REPO:-ReAqua}"
R="${OWNER}/${REPO}"
declare -A LOGIN=(
  ["Maciej Andrzejewski"]="MaciejAndrzejewski1002"
  ["Weronika Zator"]="sweeleo"
  ["Kacper Mikołajczyk"]="Krzywyyyy"
  ["Tomasz Szulski"]="282023-maker"
)
ALL_LOGINS="MaciejAndrzejewski1002 sweeleo Krzywyyyy 282023-maker"

issue_number() {
  gh issue list --repo "$R" --state all --limit 500 --json number,title \
    --jq ".[] | select(.title | startswith(\"$1:\")) | .number" </dev/null | head -n 1
}

git push origin main || exit 1
while IFS=$'\t' read -r id title section person status due note; do
  [ "$id" = "id" ] && continue
  n=$(issue_number "$id")
  [ -z "$n" ] && { echo "brak zgloszenia $id"; continue; }
  login="${LOGIN[$person]}"
  body=$(printf 'Punkt checklisty: %s\nWykonawca: %s\nTermin (plan): %s\nUwagi: %s' "$section" "$person" "$due" "$note")
  args=(--repo "$R" --body "$body" --add-assignee "$login")
  for other in $ALL_LOGINS; do
    [ "$other" != "$login" ] && args+=(--remove-assignee "$other")
  done
  gh issue edit "$n" "${args[@]}" </dev/null >/dev/null 2>&1 && echo "$id -> $login" || echo "blad: $id"
  if [ "$status" = "Done" ]; then
    gh issue close "$n" --repo "$R" --reason completed </dev/null >/dev/null 2>&1
  fi
done < docs/zadania.tsv
