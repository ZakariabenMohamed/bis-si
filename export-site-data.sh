#!/usr/bin/env bash
# Exporte 100 restaurants depuis MongoDB vers site/data/restaurants.json (lu par la page HTML)
set -euo pipefail
cd "$(dirname "$0")"
docker exec mongodb mongosh --quiet bis --eval '
  print(JSON.stringify(db.restaurants.find({}, {_id:0, restaurant_id:1, name:1, borough:1, cuisine:1, "address.street":1}).limit(100).toArray()))
' > site/data/restaurants.json
echo "Export OK : $(python3 -c "import json;print(len(json.load(open('site/data/restaurants.json'))))" 2>/dev/null || echo '?') restaurants"
