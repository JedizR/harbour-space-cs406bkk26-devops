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
        stage('Build') {
            steps {
                sh "go build main.go"
            }
        }
    }
}