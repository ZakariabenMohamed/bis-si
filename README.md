# Projet 2 — Intégration SI : Jenkins + MongoDB + Nginx (réseau `bis_network`)

## Architecture
| Conteneur | Image | Ports hôte | Volumes |
|---|---|---|---|
| `mongodb` | mongo:7.0 | 27017 | `mongo_data` |
| `jenkins` | bis/jenkins:1.0 (jenkins lts + CLI docker) | 8080 (jobs), 50000 (agents) | `jenkins_data` (JENKINS_HOME), `jenkins_conf` (config/ref) |
| `nginx1` | bis/nginx:1.0 | 80, 443 | — |
| `nginx2` | bis/nginx:1.0 | 8081, 8443 (évite le conflit avec nginx1) | — |
| `nginx-deploy` | bis/site-nginx (créé par Jenkins) | 8090, 8453 | — |

Tous les conteneurs sont sur `bis_network`. Jenkins pilote le démon Docker de l'hôte via `/var/run/docker.sock`
(approche « Docker-out-of-Docker », acceptable en TP, déconseillée en production).

## Dépôt Git (privé)
1. Créer sur GitHub/GitLab un dépôt **privé** vide `bis-si`.
2. `./git-init.sh https://github.com/<user>/bis-si.git` → pousse `main` et crée `develop`.
3. Travailler sur `develop` ; **à la fin** : `git switch main && git merge develop && git push`.
4. Créer un token (GitHub : *Settings → Developer settings → Personal access token*, droit `repo`).

## Mise en route
```bash
export REPO_URL=https://github.com/<user>/bis-si.git     # URL du dépôt privé
export JENKINS_ADMIN_PASSWORD='mot-de-passe-solide'
./setup.sh
./export-site-data.sh      # régénère site/data/restaurants.json depuis MongoDB, puis git commit/push sur develop
```
`setup.sh` : crée le réseau, les 3 volumes, construit les images, lance MongoDB, Jenkins, nginx1, nginx2,
puis importe `data/restaurants.json` (collection `bis.restaurants`).

Vérifier MongoDB : `docker exec -it mongodb mongosh bis --eval 'db.restaurants.findOne()'`

## Job Jenkins `deploy-nginx`
Le job (pipeline depuis SCM, branche `develop`, fichier `Jenkinsfile`) est pré-créé par `jenkins/ref/jobs`.
1. http://localhost:8080 → connexion `admin` / mot de passe défini.
2. *Manage Jenkins → Credentials → Global → Add* : *Username with password*, ID **`github-credentials`**, utilisateur GitHub + token.
3. Ouvrir `deploy-nginx` → *Build Now*.
4. Étapes : Checkout → `docker build` → suppression de l'ancien `nginx-deploy` → `docker run` d'un **nouveau** conteneur → test `curl`.
5. Résultat : http://localhost:8090 . Modifier `site/index.html`, commit/push sur `develop`, relancer le build : le conteneur est recréé avec les fichiers modifiés (le déclenchement automatique par `pollSCM` toutes les ~2 min est actif après le 1er build).

## Captures à insérer dans le rapport (5 à 10 pages)
`docker network ls` / inspect · `docker volume ls` · `docker ps` · dépôt privé + branches · Jenkins (page d'accueil, credentials, console du build, stage view) ·
`mongosh` (count) · nginx1/nginx2 en HTTP et HTTPS · site sur :8090 avant/après modification · historique git.

## Dépannage
* `permission denied` sur docker.sock : Jenkins tourne en `-u root` dans `setup.sh`.
* Échec du clone : vérifier l'ID `github-credentials`, le token (droit `repo`) et que la branche `develop` existe sur le dépôt.
* Port 80 occupé (IIS/Apache sous Windows) : changer le mapping de `nginx1` dans `setup.sh`.
* Certificat HTTPS auto-signé : avertissement navigateur normal.
