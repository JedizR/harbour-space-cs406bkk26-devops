pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    tools {
       go "1.27.3"
    }

    stages {
        stage('Version') {
            steps {
                sh "go version"
            }
        }
        stage('Test') {
            steps {
                sh "go test ./..."
            }
        }
        stage('Build') {
            steps {
                sh "go build main.go"
            }
        }
        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh', keyFileVariable: 'SSH_KEY', usernameVariable: 'SSH_USER')]) {
                    sh '''
                        scp -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes -i "$SSH_KEY" main "$SSH_USER@target:/home/laborant/main.new"
                        ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes -i "$SSH_KEY" "$SSH_USER@target" "chmod +x /home/laborant/main.new && mv /home/laborant/main.new /home/laborant/main && sudo systemctl restart myapp"
                    '''
                }
            }
        }
    }
}
