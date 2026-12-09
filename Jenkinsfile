
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
    }

    environment {
        INSTANCE2 = '15.252.99.42'
        DEPLOY_PATH = '/var/www/html'
    }

    stages {

        stage('Checkout Code') {
            steps {
                git branch: 'master',
                    url: 'https://github.com/vs-prasath/server01.git'
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'npm install'
            }
        }

        stage('Build Application') {
            steps {
                sh 'npm run build'
            }
        }

        stage('Deploy to EC2 Instance 2') {
            steps {
                withCredentials([
                    file(credentialsId: 'server02-ssh-key',
                         variable: 'SSH_KEY')
                ]) {
                    sh '''
                        chmod 600 "$SSH_KEY"

                        ssh -i "$SSH_KEY" \
                            -o StrictHostKeyChecking=accept-new \
                            $INSTANCE2 \
                            "sudo mkdir -p $DEPLOY_PATH &&
                             sudo chown ubuntu:ubuntu $DEPLOY_PATH"

                        scp -i "$SSH_KEY" \
                            -o StrictHostKeyChecking=accept-new \
                            -r dist/. \
                            $INSTANCE2:$DEPLOY_PATH/

                        ssh -i "$SSH_KEY" \
                            -o StrictHostKeyChecking=accept-new \
                            $INSTANCE2 \
                            "sudo systemctl reload nginx"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Application successfully deployed on EC2 Instance 2!'
        }

        failure {
            echo 'CI/CD Pipeline failed. Check console output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
