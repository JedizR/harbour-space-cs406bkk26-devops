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
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'target-ssh',
                    keyFileVariable: 'SSH_KEY',
                    usernameVariable: 'SSH_USER'
                )]) {
                    sh 'ansible-playbook -i hosts.ini --private-key=$SSH_KEY --user=$SSH_USER playbook.yml'
                }
            }
        }
    }
}
