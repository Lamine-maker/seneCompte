pipeline {
    agent any
    tools {
        maven 'maven-3.9'
    }
    environment {
        DOCKERHUB_USER = 'laminemaker'
        IMAGE = "${DOCKERHUB_USER}/misid-app"
    }
    stages {
        stage('Build') {
            steps {
                sh 'mvn -B -ntp clean compile'
            }
        }
        stage('Test') {
            steps {
                sh 'mvn -B -ntp test'
            }
            post {
                always { junit 'target/surefire-reports/*.xml' }
            }
        }
        stage('Package') {
            steps {
                sh 'mvn -B -ntp package -DskipTests'
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }
        stage('Image Docker') {
            steps {
                sh 'docker build -t $IMAGE:$BUILD_NUMBER -t $IMAGE:latest .'
                // test de fumée
                sh '''
                    docker rm -f smoke-senecompte >/dev/null 2>&1 || true
                    docker run -d --name smoke-senecompte $IMAGE:$BUILD_NUMBER
                    for i in $(seq 1 30); do
                        if docker logs smoke-senecompte 2>&1 | grep -q "Hello World!"; then
                            docker rm -f smoke-senecompte
                            exit 0
                        fi
                        sleep 2
                    done
                    docker logs smoke-senecompte
                    docker rm -f smoke-senecompte
                    exit 1
                '''
            }
        }
        stage('Push Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                        usernameVariable: 'DH_USER', passwordVariable: 'DH_TOKEN')]) {
                    sh '''
                        echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
                        docker push $IMAGE:$BUILD_NUMBER
                        docker push $IMAGE:latest
                    '''
                }
            }
        }
    }
    post {
        always { sh 'docker logout || true' }
        success { echo "Image publiée : ${IMAGE}:${BUILD_NUMBER}" }
        failure { echo 'Échec : lire la première erreur dans la console' }
    }
}