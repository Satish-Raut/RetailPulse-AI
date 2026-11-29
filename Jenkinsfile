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
        // ── STAGE 1: DevSecOps Secret Scanning (Gitleaks) ──────────────────────
        stage('Gitleaks Secret Scan') {
            steps {
                echo 'Running Gitleaks Secret Scan via Docker...'
                bat 'docker run --rm -v "%WORKSPACE%:/path" zricethezav/gitleaks:latest detect --source="/path" --no-git --verbose'
            }
        }

        // ── STAGE 2: Backend Unit Tests ────────────────────────────────────────
        stage('Backend Unit Tests') {
            steps {
                echo 'Installing test dependencies and running tests...'
                dir('backend') {
                    bat '''
                        python -m pip install --quiet --no-warn-script-location -r requirements.txt
                        python -m unittest discover -s tests -v
                    '''
                }
            }
        }

        // ── STAGE 3: Build Docker Images ───────────────────────────────────────
        stage('Build Docker Images') {
            steps {
                echo 'Building Docker Images...'
                bat "docker build -t ${BACKEND_IMAGE} .\\backend"
                bat "docker build --build-arg VITE_API_BASE_URL=/api -t ${FRONTEND_IMAGE} .\\frontend"
            }
        }

        // ── STAGE 4: Container Vulnerability Scan (Trivy) ──────────────────────
        stage('Trivy Security Scan') {
            steps {
                echo 'Scanning Docker images with Trivy...'
                bat "docker run --rm -v //var/run/docker.sock:/var/run/docker.sock aquasec/trivy:latest image --severity CRITICAL --format table ${BACKEND_IMAGE}"
                bat "docker run --rm -v //var/run/docker.sock:/var/run/docker.sock aquasec/trivy:latest image --severity CRITICAL --format table ${FRONTEND_IMAGE}"
            }
        }

        // ── STAGE 5: Push to Docker Hub ────────────────────────────────────────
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

        // ── STAGE 6: Deploy to AWS EC2 via SSM ─────────────────────────────────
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

        // ── STAGE 7: Smoke Test ────────────────────────────────────────────────
        stage('Smoke Test') {
            steps {
                echo 'Verifying live health endpoint on AWS...'
                bat 'curl -s http://3.109.80.204/api/health'
            }
        }
    }

    post {
        success {
            echo "=========================================================="
            echo " SUCCESS: Full CI/CD Pipeline Passed!"
            echo "  - Gitleaks Secret Scan: PASSED"
            echo "  - Unit Tests:           PASSED"
            echo "  - Trivy Container Scan: PASSED"
            echo "  - Image Push:           PASSED"
            echo "  - AWS EC2 Deploy:       PASSED"
            echo " Live URL: http://3.109.80.204"
            echo "=========================================================="
        }
        failure {
            echo "FAILED: Pipeline failed. Check console output for details."
        }
    }
}
