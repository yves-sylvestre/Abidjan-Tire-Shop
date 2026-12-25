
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
        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh '''
                        mvn -B org.sonarsource.scanner.maven:sonar-maven-plugin:34.224.102.236:sonar \
                          -Dsonar.projectKey=abidjan-tire-shop \
                          -Dsonar.projectName="Abidjan Tire Shop"
                    '''
                }
            }
        }
stage('Quality Gate') {
    steps {
        timeout(time: 5, unit: 'MINUTES') {
            waitForQualityGate abortPipeline: true
        }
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


        stage('Deploy and Verify') {
            steps {
                sh '''
                    set -eu

                    PREVIOUS_IMAGE=$(docker inspect --format='{{.Config.Image}}' ${CONTAINER_NAME})
                    echo "Previous image: ${PREVIOUS_IMAGE}"

                                        if ! docker stop ${CONTAINER_NAME}; then
                        echo "Could not stop the existing container. Aborting."
                        exit 1
                    fi

                    if ! docker rm ${CONTAINER_NAME}; then
                        echo "Could not remove the stopped container. Restarting it."
                        docker start ${CONTAINER_NAME} || true
                        exit 1
                    fi

                    rollback() {
                        echo "Deployment failed. Restoring previous image."
                        docker rm -f ${CONTAINER_NAME} || true
                        docker run -d \
                          --name ${CONTAINER_NAME} \
                          -p ${APP_PORT}:8080 \
                          -v ${VOLUME_NAME}:/usr/local/tomcat/data \
                          ${PREVIOUS_IMAGE}
                    }

                    if ! docker run -d \
                      --name ${CONTAINER_NAME} \
                      -p ${APP_PORT}:8080 \
                      -v ${VOLUME_NAME}:/usr/local/tomcat/data \
                      ${IMAGE_NAME}:${BUILD_NUMBER}; then
                        rollback
                        exit 1
                    fi

                    HEALTHY=0
                    for i in $(seq 1 30); do
                        if curl -fsS http://localhost:${APP_PORT}/ > /dev/null; then
                            HEALTHY=1
                            break
                        fi
                        sleep 5
                    done

                    if [ "$HEALTHY" -ne 1 ]; then
                        echo "Health check failed."
                        rollback
                        exit 1
                    fi

                    echo "New application is healthy."
                '''
            }
        }
    }
}
