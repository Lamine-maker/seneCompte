pipeline {
    agent any

    stages {
        stage('Build') {
            steps {
                sh './mvnw -B clean compile'
            }

        }

        stage('Qualité') {
            parallel {
                stage('Tests unitaires') {
                    steps {
                        sh './mvnw -B test'
                    }
                    post {
                        always {
                            junit testResults: 'target/surefire-reports/*.xml',
                                  allowEmptyResults: true
                        }
                    }
                }
                stage('Checkstyle') {
                    steps {
//                        sh './mvnw -B checkstyle:check'
                        echo 'Checkstyle skipped for this project'
                    }
                }
            }
        }

        stage('Package') {
            steps {
                sh './mvnw -B package -DskipTests'
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }

    }

}