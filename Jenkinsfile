
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'abidjan-tire-shop'
        CONTAINER_NAME = 'tire-shop-persistent'
        VOLUME_NAME = 'tireshop-data'
        APP_PORT = '8081'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build and Test') {
            steps {
                sh 'mvn -B clean verify'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                      -t ${IMAGE_NAME}:${BUILD_NUMBER} \
                      .
                '''
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    docker stop ${CONTAINER_NAME} || true
                    docker rm ${CONTAINER_NAME} || true

                    docker run -d \
                      --name ${CONTAINER_NAME} \
                      -p ${APP_PORT}:8080 \
                      -v ${VOLUME_NAME}:/usr/local/tomcat/data \
                      ${IMAGE_NAME}:${BUILD_NUMBER}
                '''
            }
        }

        stage('Health Check') {
            steps {
                sh '''
                    for i in $(seq 1 30); do
                        if curl -fsS http://localhost:${APP_PORT}/ > /dev/null; then
                            echo "Application is healthy"
                            exit 0
                        fi
                        sleep 5
                    done

                    echo "Application health check failed"
                    exit 1
                '''
            }
        }
    }
}
