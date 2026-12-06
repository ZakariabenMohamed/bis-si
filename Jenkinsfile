pipeline {
  agent any
  options { timestamps() }
  triggers { pollSCM('H/2 * * * *') }
  environment {
    IMAGE      = 'bis/site-nginx'
    CONTAINER  = 'nginx-deploy'
    NETWORK    = 'bis_network'
    HOST_HTTP  = '8090'
    HOST_HTTPS = '8453'
  }
  stages {
    stage('Checkout') {
      steps { checkout scm }
    }
    stage('Build image') {
      steps {
        sh 'docker build -t ${IMAGE}:${BUILD_NUMBER} -t ${IMAGE}:latest -f nginx/Dockerfile .'
      }
    }
    stage('Deploy') {
      steps {
        sh '''
          docker rm -f ${CONTAINER} 2>/dev/null || true
          docker run -d --name ${CONTAINER} --network ${NETWORK} \
            -p ${HOST_HTTP}:80 -p ${HOST_HTTPS}:443 ${IMAGE}:${BUILD_NUMBER}
        '''
      }
    }
    stage('Smoke test') {
      steps { sh 'sleep 3 && curl -fsS http://${CONTAINER}/ | grep -qi restaurants' }
    }
  }
  post {
    success { echo "Déployé : http://localhost:${HOST_HTTP}" }
    failure { sh 'docker logs ${CONTAINER} || true' }
  }
}
