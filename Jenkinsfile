pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'Dockerhub01/server01'
        SERVER_IP = '15.207.223.116'
        SERVER_USER = 'ubuntu'
    }

    stages {

        stage('Checkout Code') {
            steps {
                git branch: 'master',
                    url: 'https://github.com/vs-prasath/server01.git'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t $DOCKER_IMAGE:$BUILD_NUMBER .
                    docker tag $DOCKER_IMAGE:$BUILD_NUMBER $DOCKER_IMAGE:latest
                '''
            }
        }

        stage('Login to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'prasathvs07',
                        passwordVariable: 'Prasath@230881'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_PASS" | docker login \
                        -u "$DOCKER_USER" --password-stdin
                    '''
                }
            }
        }

        stage('Push Docker Image') {
            steps {
                sh '''
                    docker push $DOCKER_IMAGE:$BUILD_NUMBER
                    docker push $DOCKER_IMAGE:latest
                    docker logout
                '''
            }
        }

        stage('Deploy to Server 2') {
            steps {
                sshagent(credentials: ['deploy-server-ssh']) {
                    sh '''
                        ssh $SERVER_USER@$SERVER_IP "
                            docker pull $DOCKER_IMAGE:$BUILD_NUMBER

                            docker rm -f server01 || true

                            docker run -d \
                                --name server01 \
                                --restart unless-stopped \
                                -p 80:80 \
                                $DOCKER_IMAGE:$BUILD_NUMBER
                        "
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Application deployed successfully!'
        }

        failure {
            echo 'CI/CD Pipeline failed. Check console output.'
        }
    }
}
