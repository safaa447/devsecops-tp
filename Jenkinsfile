
pipeline {
    agent any

    stages {
        stage('Install') {
            steps {
                bat '"C:\\Users\\PC\\AppData\\Local\\Programs\\Python\\Python313\\python.exe" -m venv venv'
                bat 'venv\\Scripts\\python.exe -m pip install -r requirements.txt pytest bandit'
            }
        }

        stage('Check Docker') {
            steps {
                bat 'docker --version'
                bat 'docker info'
            }
        }

        stage('Tests') {
            steps {
                bat 'venv\\Scripts\\python.exe -m pytest tests/'
            }
        }

        stage('SAST - Bandit') {
            steps {
                bat 'venv\\Scripts\\bandit -r src -ll'
            }
        }

        stage('Secrets - Gitleaks') {
            steps {
                bat 'docker run --rm -v "%WORKSPACE%:/repo" ghcr.io/gitleaks/gitleaks:latest git --redact /repo'
            }
        }

        stage('Build') {
            steps {
                bat 'docker build -t devsecops-app .'
            }
        }

        stage('Scan - Trivy') {
            steps {
                bat 'trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 devsecops-app'
            }
        }

        stage('Run') {
            steps {
                bat 'docker run -d --name devsecops-test -p 5000:5000 devsecops-app'
                sleep 10
            }
        }

        stage('DAST - ZAP') {
            steps {
                bat 'docker run --rm -v "%WORKSPACE%:/zap/wrk/:rw" ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t http://host.docker.internal:5000 -r zap.html -I'
            }
        }
    }

    post {
        always {
            bat 'docker rm -f devsecops-test || exit 0'
            archiveArtifacts artifacts: 'zap.html', allowEmptyArchive: true
        }
    }
}
