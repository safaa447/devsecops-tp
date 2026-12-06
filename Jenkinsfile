
pipeline {
    agent any

    options {
        timeout(time: 40, unit: 'MINUTES')
        timestamps()
    }

    stages {

        stage('Install') {
            steps {
                bat '"C:\\Users\\PC\\AppData\\Local\\Programs\\Python\\Python313\\python.exe" -m venv venv'
                bat 'venv\\Scripts\\python.exe -m pip install --upgrade pip'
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
                bat 'venv\\Scripts\\python.exe -m pytest tests/ -v'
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
                bat 'docker save -o devsecops-app.tar devsecops-app'

                bat 'docker run --rm -v "%WORKSPACE%:/work" aquasec/trivy:latest image --input /work/devsecops-app.tar --timeout 15m --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1'
            }
        }

        stage('Run') {
            steps {
                bat 'docker rm -f devsecops-test 2>NUL || exit /b 0'
                bat 'docker run -d --name devsecops-test -p 5000:5000 devsecops-app'
                sleep time: 10, unit: 'SECONDS'
                bat 'docker ps'
            }
        }

        stage('DAST - ZAP') {
            steps {
                bat 'docker run --rm -v "%WORKSPACE%:/zap/wrk/:rw" ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t http://host.docker.internal:5000 -r /zap/wrk/zap.html -I'
            }
        }
    }

    post {
        always {
            bat 'docker rm -f devsecops-test 2>NUL || exit /b 0'
            archiveArtifacts artifacts: 'zap.html', allowEmptyArchive: true
            bat 'if exist devsecops-app.tar del devsecops-app.tar'
        }
    }
}
