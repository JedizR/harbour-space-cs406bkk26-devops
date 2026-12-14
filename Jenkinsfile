pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    tools {
       go "1.27.3"
    }

    environment {
        IMAGE = "ttl.sh/jedizr-cs406-${BUILD_NUMBER}:1h"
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
                sh '''
                    set -e
                    docker build -t "$IMAGE" .
                    docker push "$IMAGE"
                '''
            }
        }
        stage('Deploy to Kubernetes') {
            steps {
                withKubeConfig([credentialsId: 'kubernetes-token', serverUrl: 'https://kubernetes:6443']) {
                    sh '''
                        set -e
                        sed "s|image: .*|image: $IMAGE|" pod.yaml > /tmp/pod.yaml
                        kubectl apply --overwrite=true -f /tmp/pod.yaml
                        kubectl apply -f svc.yaml
                        kubectl wait --for=condition=Ready pod/myapp --timeout=120s
                        kubectl get pod myapp -o wide
                    '''
                }
            }
        }
    }
}
