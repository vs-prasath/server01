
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

        // Stage 1: Get source code from GitHub
        stage('Git Checkout') {
            steps {
                git branch: 'master',
                    url: 'https://github.com/vs-prasath/server01.git'
            }
        }

        // Stage 2: Prepare website files
        stage('Prepare Website Files') {
            steps {
                sh '''
                    tar --exclude=.git \
                        --exclude=Jenkinsfile \
                        -czf /tmp/website-${BUILD_NUMBER}.tar.gz .
                '''
            }
        }

        // Stage 3: Test SSH connection
        stage('Test SSH Key') {
            steps {
                sshagent(credentials: ['server2-ssh']) {
                    sh '''
                        echo "Checking SSH private key..."
                        ssh-add -l

                        echo "Connecting to Server 2..."
                        ssh -o StrictHostKeyChecking=accept-new \
                            -o BatchMode=yes \
                            $SERVER_USER@$SERVER_IP hostname
                    '''
                }
            }
        }

        // Stage 4: Transfer website files
        stage('Transfer Files to Server02') {
            steps {
                sshagent(credentials: ['server2-ssh']) {
                    sh '''
                        ssh -o StrictHostKeyChecking=accept-new \
                            $SERVER_USER@$SERVER_IP \
                            "mkdir -p /tmp/website"

                        scp -o StrictHostKeyChecking=accept-new \
                            /tmp/website-${BUILD_NUMBER}.tar.gz \
                            $SERVER_USER@$SERVER_IP:/tmp/website/
                    '''
                }
            }
        }

        // Stage 5: Deploy website to Nginx
        stage('Deploy Website to Nginx') {
            steps {
                sshagent(credentials: ['server2-ssh']) {
                    sh '''
                        ssh -o StrictHostKeyChecking=accept-new \
                            $SERVER_USER@$SERVER_IP \
                            "
                            sudo mkdir -p $DEPLOY_PATH &&
                            sudo find $DEPLOY_PATH -mindepth 1 -maxdepth 1 -exec rm -rf {} + &&
                            sudo tar -xzf /tmp/website/website-${BUILD_NUMBER}.tar.gz -C $DEPLOY_PATH &&
                            sudo nginx -t &&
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
