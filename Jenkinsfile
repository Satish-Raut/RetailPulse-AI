pipeline {
    agent any

    environment {
        DOCKERHUB_USER  = 'devenvsatish'
        BACKEND_IMAGE   = "${DOCKERHUB_USER}/retailpulse-backend:v3"
        FRONTEND_IMAGE  = "${DOCKERHUB_USER}/retailpulse-frontend:v3"
        EC2_INSTANCE_ID = 'i-05905e24dde1d87ea'
        AWS_REGION      = 'ap-south-1'
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }

        stage('Backend Unit Tests') {
            steps {
                echo 'Running Backend Unit Tests...'
                dir('backend') {
                    bat 'python -m unittest discover -s tests -v'
                }
            }
        }

        stage('Build Docker Images') {
            steps {
                echo 'Building Docker Images...'
                bat "docker build -t ${BACKEND_IMAGE} .\\backend"
                bat "docker build --build-arg VITE_API_BASE_URL=/api -t ${FRONTEND_IMAGE} .\\frontend"
            }
        }

        stage('Push to Docker Hub') {
            steps {
                echo 'Pushing Images to Docker Hub...'
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DH_USER',
                    passwordVariable: 'DH_PASS'
                )]) {
                    bat "docker login -u %DH_USER% -p %DH_PASS%"
                    bat "docker push ${BACKEND_IMAGE}"
                    bat "docker push ${FRONTEND_IMAGE}"
                    bat "docker logout"
                }
            }
        }

        stage('Deploy to AWS EC2') {
            steps {
                echo 'Triggering EC2 Deployment via AWS SSM...'
                bat """
                    aws ssm send-command ^
                      --instance-ids ${EC2_INSTANCE_ID} ^
                      --document-name AWS-RunShellScript ^
                      --parameters commands=["cd /opt/retailpulse && sudo docker compose pull && sudo docker compose up -d"] ^
                      --region ${AWS_REGION}
                """
            }
        }

        stage('Smoke Test') {
            steps {
                echo 'Verifying live health endpoint...'
                bat 'curl -s http://3.109.80.204/api/health'
            }
        }
    }

    post {
        success {
            echo "=========================================================="
            echo " SUCCESS: Build, Test, Push & Deploy completed successfully!"
            echo " Live URL: http://3.109.80.204"
            echo "=========================================================="
        }
        failure {
            echo "FAILED: Pipeline failed. Check console output for errors."
        }
    }
}
