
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
                            -r index.html \
                            $INSTANCE2:/tmp/index.html

                        ssh -i "$SSH_KEY" \
                            $INSTANCE2 \
                            "sudo cp /tmp/index.html $DEPLOY_PATH/index.html &&
                             sudo systemctl reload nginx"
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
            echo 'Deployment failed. Check console output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
