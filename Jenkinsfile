pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    environment {
        IMAGE    = "myapp:${env.BUILD_NUMBER}"
        SSH_OPTS = "-o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes -o ConnectTimeout=10"
    }

    stages {
        stage('Version') {
            steps { sh 'node --version && npm --version' }
        }

        stage('Install') {
            steps { sh 'npm install' }
        }

        stage('Test') {
            steps { sh 'node --test' }
        }

        stage('Deploy to target') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'lab-ssh',
                        keyFileVariable: 'KEY', usernameVariable: 'SSH_USER')]) {
                    sh '''
                        set -e
                        OPTS="$SSH_OPTS -i $KEY"
                        ssh $OPTS $SSH_USER@target "rm -rf ~/app && mkdir -p ~/app"
                        tar czf - index.js package.json node_modules | \
                            ssh $OPTS $SSH_USER@target "tar xzf - -C /home/$SSH_USER/app"
                        scp $OPTS myapp.service $SSH_USER@target:/tmp/myapp.service
                        ssh $OPTS $SSH_USER@target "
                            set -e
                            sudo mv /tmp/myapp.service /etc/systemd/system/myapp.service
                            sudo systemctl daemon-reload
                            sudo systemctl enable myapp
                            sudo systemctl restart myapp
                            sleep 3
                            curl -sf http://localhost:4444/
                        "
                    '''
                }
            }
        }

        stage('Deploy to docker') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'lab-ssh',
                        keyFileVariable: 'KEY', usernameVariable: 'SSH_USER')]) {
                    sh '''
                        set -e
                        OPTS="$SSH_OPTS -i $KEY"
                        ssh $OPTS $SSH_USER@docker "rm -rf ~/build && mkdir -p ~/build"
                        tar czf - index.js package.json Dockerfile | \
                            ssh $OPTS $SSH_USER@docker "tar xzf - -C /home/$SSH_USER/build"
                        ssh $OPTS $SSH_USER@docker "
                            set -e
                            cd ~/build
                            docker build -t $IMAGE -t myapp:latest .
                            docker rm -f myapp || true
                            docker run -d --name myapp --restart unless-stopped -p 4444:4444 $IMAGE
                            sleep 3
                            curl -sf http://localhost:4444/
                        "
                    '''
                }
            }
        }

        stage('Deploy to kubernetes') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'lab-ssh',
                        keyFileVariable: 'KEY', usernameVariable: 'SSH_USER')]) {
                    sh '''
                        set -e
                        OPTS="$SSH_OPTS -i $KEY"
                        ssh $OPTS $SSH_USER@docker "docker save $IMAGE" > myapp.tar
                        scp $OPTS myapp.tar $SSH_USER@kubernetes:/tmp/myapp.tar
                        ssh $OPTS $SSH_USER@kubernetes "
                            set -e
                            if command -v k3s >/dev/null 2>&1; then
                                sudo k3s ctr images import /tmp/myapp.tar
                            else
                                sudo ctr -n k8s.io images import /tmp/myapp.tar
                            fi
                        "
                        sed "s|IMAGE_PLACEHOLDER|docker.io/library/$IMAGE|" k8s.yaml > k8s.rendered.yaml
                        scp $OPTS k8s.rendered.yaml $SSH_USER@kubernetes:/tmp/k8s.yaml
                        ssh $OPTS $SSH_USER@kubernetes "
                            set -e
                            kubectl apply -f /tmp/k8s.yaml
                            kubectl rollout status deploy/myapp --timeout=150s
                            kubectl get deploy,svc,endpoints -l app=myapp
                        "
                    '''
                }
            }
        }
    }
}
