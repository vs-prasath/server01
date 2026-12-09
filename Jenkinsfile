
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
    }

    environment {
        SERVER_USER = 'ubuntu'
        SERVER_IP = '172.31.0.198'
        DEPLOY_PATH = '/var/www/html'
    }

    stages {

        stage('Git Checkout') {
            steps {
                git branch: 'master',
                    url: 'https://github.com/vs-prasath/server01.git'
            }
        }

        stage('Prepare Website Files') {
            steps {
                sh '''
                    tar --exclude=.git \
                        --exclude=Jenkinsfile \
                        -czf /tmp/website-${BUILD_NUMBER}.tar.gz .
                '''
            }
        }

        stage('Transfer Files to Server02') {
            steps {
                withCredentials([
                    file(credentialsId: 'server02-ssh-key',
                         variable: 'SSH_KEY')
                ]) {
                    sh '''
                        chmod 600 "$SSH_KEY"

                        ssh -i "$SSH_KEY" \
                            -o StrictHostKeyChecking=accept-new \
                            $SERVER_USER@$SERVER_IP \
                            "mkdir -p /tmp/website"

                        scp -i "$SSH_KEY" \
                            -o StrictHostKeyChecking=accept-new \
                            /tmp/website-${BUILD_NUMBER}.tar.gz \
                            $SERVER_USER@$SERVER_IP:/tmp/website/
                    '''
                }
            }
        }

        stage('Deploy Website to Nginx') {
            steps {
                withCredentials([
                    file(credentialsId: 'server02-ssh-key',
                         variable: 'SSH_KEY')
                ]) {
                    sh '''
                        ssh -i "$SSH_KEY" \
                            -o StrictHostKeyChecking=accept-new \
                            $SERVER_USER@$SERVER_IP \
                            "
                            sudo mkdir -p $DEPLOY_PATH &&
                            sudo find $DEPLOY_PATH -mindepth 1 -maxdepth 1 -exec rm -rf {} + &&
                            sudo tar -xzf /tmp/website/website-${BUILD_NUMBER}.tar.gz -C $DEPLOY_PATH &&
                            sudo systemctl reload nginx &&
                            rm -rf /tmp/website
                            "
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Website deployed successfully on Server02!'
        }

        failure {
            echo 'Website deployment failed! Check Console Output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
