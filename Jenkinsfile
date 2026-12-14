pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    tools {
       go "1.27.3"
    }

    environment {
        EC2_HOST = "56.10.7.46"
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
                sh "CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o main main.go"
            }
        }
        stage('Deploy to EC2') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'ec2-ssh',
                        keyFileVariable: 'SSH_KEY', usernameVariable: 'SSH_USER')]) {
                    sh '''
                        set -e
                        OPTS="-o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes -o ConnectTimeout=5 -i $SSH_KEY"

                        for i in $(seq 1 24); do
                            ssh $OPTS "$SSH_USER@$EC2_HOST" true && break
                            echo "waiting for sshd on $EC2_HOST ($i)"
                            sleep 5
                        done

                        scp $OPTS main ec2.service "$SSH_USER@$EC2_HOST:/home/$SSH_USER/"
                        ssh $OPTS "$SSH_USER@$EC2_HOST" "
                            set -e
                            chmod +x /home/$SSH_USER/main
                            sudo mv /home/$SSH_USER/ec2.service /etc/systemd/system/main.service
                            sudo systemctl daemon-reload
                            sudo systemctl enable main.service
                            sudo systemctl restart main.service
                            sleep 2
                            curl -sf http://localhost:4444/
                        "
                    '''
                }
            }
        }
    }
}