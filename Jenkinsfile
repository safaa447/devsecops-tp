
pipeline {
    agent any

    options {
        timeout(time: 40, unit: 'MINUTES')
        timestamps()
    }

    stages {

        // 1. Installation des dependances Python
        stage('Install') {
            steps {
                bat '"C:\\Users\\PC\\AppData\\Local\\Programs\\Python\\Python313\\python.exe" -m venv venv'

                bat 'venv\\Scripts\\python.exe -m pip install --upgrade pip'

                bat 'venv\\Scripts\\python.exe -m pip install -r requirements.txt pytest bandit'
            }
        }

        // 2. Verification de Docker
        stage('Check Docker') {
            steps {
                bat 'docker --version'
                bat 'docker info'
            }
        }

        // 3. Tests unitaires
        stage('Tests') {
            steps {
                bat 'venv\\Scripts\\python.exe -m pytest tests/ -v'
            }
        }

        // 4. Analyse statique avec Bandit
        stage('SAST - Bandit') {
            steps {
                bat 'venv\\Scripts\\bandit -r src -ll'
            }
        }

        // 5. Detection des secrets avec Gitleaks
        stage('Secrets - Gitleaks') {
            steps {
                bat 'docker run --rm -v "%WORKSPACE%:/repo" ghcr.io/gitleaks/gitleaks:latest git --redact /repo'
            }
        }

        // 6. Construction de l'image Docker
        stage('Build') {
            steps {
                bat 'docker build --no-cache -t devsecops-app .'

                bat 'docker run --rm devsecops-app python -m pip show setuptools'

                bat 'docker run --rm devsecops-app python -m pip check'
            }
        }

        // 7. Analyse des vulnerabilites avec Trivy
        stage('Scan - Trivy') {
            steps {
                bat 'docker save -o devsecops-app.tar devsecops-app'

                bat '''
                docker run --rm ^
                -v "%WORKSPACE%:/work" ^
                aquasec/trivy:latest image ^
                --input /work/devsecops-app.tar ^
                --timeout 15m ^
                --severity HIGH,CRITICAL ^
                --ignore-unfixed ^
                --exit-code 1
                '''
            }
        }

        // 8. Lancement de l'application
        stage('Run') {
            steps {
                bat 'docker rm -f devsecops-test 2>NUL || exit /b 0'

                bat 'docker run -d --name devsecops-test -p 5000:5000 devsecops-app'

                sleep time: 10, unit: 'SECONDS'

                bat 'docker ps'

                // Verification que l'application repond
                bat 'curl.exe -f http://localhost:5000'
            }
        }

        // 9. Analyse dynamique avec OWASP ZAP
        stage('DAST - ZAP') {
            steps {
                bat '''
                docker run --rm ^
                -v "%WORKSPACE%:/zap/wrk/:rw" ^
                ghcr.io/zaproxy/zaproxy:stable ^
                zap-baseline.py ^
                -t http://host.docker.internal:5000 ^
                -r /zap/wrk/zap.html ^
                -I
                '''
            }
        }
    }

    post {

        always {
            // Nettoyage du conteneur
            bat 'docker rm -f devsecops-test 2>NUL || exit /b 0'

            // Archivage du rapport ZAP
            archiveArtifacts artifacts: 'zap.html', allowEmptyArchive: true

            // Suppression du fichier TAR
            bat 'if exist devsecops-app.tar del devsecops-app.tar'
        }

        success {
            echo 'SUCCESS: Tous les stages DevSecOps sont termines avec succes.'
        }

        failure {
            echo 'FAILURE: Le pipeline a echoue. Verifier le stage en erreur.'
        }
    }
}

// Test trigger automatique

// verify clean single trigger

// verify clean single trigger

// test single trigger after restart
