pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    tools {
       go "1.27.3"
    }

    environment {
        IMAGE = "docker.io/jedizr/cs406-app:${BUILD_NUMBER}"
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
        stage('Docker Image Build and Push') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                        usernameVariable: 'HUB_USER', passwordVariable: 'HUB_TOKEN')]) {
                    sh '''
                        set +x
                        printf '%s' "$HUB_TOKEN" | docker login --username "$HUB_USER" --password-stdin
                        docker build -t "$IMAGE" .
                        docker push "$IMAGE"
                        docker logout
                    '''
                }
            }
        }
        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh',
                        keyFileVariable: 'SSH_KEY', usernameVariable: 'SSH_USER')]) {
                    sh '''
                        ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
                            -i "$SSH_KEY" "$SSH_USER"@docker "
                                set -e
                                docker pull $IMAGE
                                docker rm -f cs406-app 2>/dev/null || true
                                docker run -d --name cs406-app -p 4444:4444 $IMAGE
                            "
                    '''
                }
            }
        }
    }
}
