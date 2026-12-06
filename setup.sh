#!/usr/bin/env bash
# Mise en place complète de l'infrastructure (idempotent) : réseau, volumes, MongoDB, Jenkins, 2 x Nginx
set -euo pipefail
cd "$(dirname "$0")"

NET=bis_network
REPO_URL="${REPO_URL:-https://github.com/CHANGE_ME/bis-si.git}"   # export REPO_URL=... avant de lancer
JENKINS_ADMIN_PASSWORD="${JENKINS_ADMIN_PASSWORD:-admin123}"

echo "### 1. Réseau"
docker network inspect "$NET" >/dev/null 2>&1 || docker network create "$NET"

echo "### 2. Volumes"
for v in jenkins_data jenkins_conf mongo_data; do docker volume create "$v" >/dev/null; done

echo "### 3. Images"
docker build -t bis/nginx:1.0 -f nginx/Dockerfile .
docker build -t bis/jenkins:1.0 --build-arg REPO_URL="$REPO_URL" jenkins/

run() { # run <nom> <args...> : recrée le conteneur
  local name=$1; shift
  docker rm -f "$name" >/dev/null 2>&1 || true
  docker run -d --name "$name" --network "$NET" --restart unless-stopped "$@"
}

echo "### 4. MongoDB (27017 publié sur localhost)"
run mongodb -p 27017:27017 -v mongo_data:/data/db mongo:7.0

echo "### 5. Jenkins (8080 = interface, 50000 = agents)"
run jenkins -u root -p 8080:8080 -p 50000:50000 \
  -v jenkins_data:/var/jenkins_home \
  -v jenkins_conf:/usr/share/jenkins/ref \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -e JENKINS_ADMIN_PASSWORD="$JENKINS_ADMIN_PASSWORD" \
  bis/jenkins:1.0

echo "### 6. Deux serveurs Nginx (ports distincts pour éviter tout conflit)"
run nginx1 -p 80:80   -p 443:443   bis/nginx:1.0
run nginx2 -p 8081:80 -p 8443:443  bis/nginx:1.0

echo "### 7. Import de la collection restaurants"
until docker exec mongodb mongosh --quiet --eval 'db.runCommand({ping:1}).ok' 2>/dev/null | grep -q 1; do sleep 2; done
docker cp data/restaurants.json mongodb:/tmp/restaurants.json
docker exec mongodb mongoimport --db bis --collection restaurants --drop --file /tmp/restaurants.json
docker exec mongodb mongosh --quiet bis --eval 'print("restaurants:", db.restaurants.countDocuments())'

cat <<MSG

Terminé.
  Nginx 1     : http://localhost        | https://localhost       (certificat auto-signé)
  Nginx 2     : http://localhost:8081   | https://localhost:8443
  Jenkins     : http://localhost:8080   (admin / \$JENKINS_ADMIN_PASSWORD)
  MongoDB     : mongodb://localhost:27017
  Site déployé par Jenkins (après le 1er build) : http://localhost:8090
MSG
