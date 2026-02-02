pipeline {
    agent any

    tools {
        // Must match the name in "Manage Jenkins" -> "Global Tool Configuration"
        nodejs 'Node18' 
    }

    environment {
        // Keeps logs tidy
        CI = 'true' 
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install Dependencies') {
            parallel {
                stage('Backend Install') {
                    steps {
                        dir('backend') {
                            sh 'npm install'
                        }
                    }
                }
                stage('Frontend Install') {
                    steps {
                        dir('frontend') {
                            sh 'npm install'
                        }
                    }
                }
            }
        }

        stage('Run Tests') {
            steps {
                // Placeholder for tests. Uncomment when you have tests written.
                echo "Skipping tests for now..."
                // dir('backend') { sh 'npm test' }
                // dir('frontend') { sh 'npm test' }
            }
        }

        stage('Build Artifacts') {
            parallel {
                stage('Build Backend') {
                    steps {
                        dir('backend') {
                            sh 'npm run build'
                            // Prune dev dependencies to keep deployment light
                            sh 'rm -rf node_modules'
                        }
                    }
                }
                stage('Build Frontend') {
                    steps {
                        dir('frontend') {
                            sh 'npm run build'
                        }
                    }
                }
            }
        }

        stage('Deploy to Server') {
            steps {
                script {
                    // Ensure scripts are executable
                    sh 'chmod +x ./scripts/deploy.sh'
                    sh 'chmod +x ./scripts/rollback.sh'
                    
                    // Run the deployment script
                    // Arguments: BUILD_NUMBER (for backup naming), WORKSPACE (path to code)
                    sh "./scripts/deploy.sh ${env.BUILD_NUMBER} ${env.WORKSPACE}"
                }
            }
        }
    }

    post {
        always {
            cleanWs() // Clean up workspace to save disk space
        }
        success {
            echo "✅ Deployment of Build #${env.BUILD_NUMBER} Successful!"
        }
        failure {
            echo "❌ Deployment Failed. Auto-rollback should have been triggered."
        }
    }
}
