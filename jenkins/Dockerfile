FROM jenkins/jenkins:lts-jdk17
USER root
# CLI Docker : Jenkins pilote le démon de l'hôte via /var/run/docker.sock
RUN apt-get update && apt-get install -y --no-install-recommends docker-cli git curl \
 && rm -rf /var/lib/apt/lists/*

ENV JAVA_OPTS="-Djenkins.install.runSetupWizard=false"
COPY ref/plugins.txt /usr/share/jenkins/ref/plugins.txt
RUN jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt

# Configuration "as code" copiée dans JENKINS_HOME au 1er démarrage
COPY ref/init.groovy.d/ /usr/share/jenkins/ref/init.groovy.d/
COPY ref/jobs/ /usr/share/jenkins/ref/jobs/
ARG REPO_URL=https://github.com/CHANGE_ME/bis-si.git
RUN sed -i "s|CHANGE_ME_REPO_URL|${REPO_URL}|" /usr/share/jenkins/ref/jobs/deploy-nginx/config.xml

EXPOSE 8080 50000
