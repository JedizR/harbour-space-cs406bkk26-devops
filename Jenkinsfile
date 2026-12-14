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
