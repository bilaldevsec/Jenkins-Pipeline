pipeline {
    agent any

    tools {
        nodejs 'Node18' 
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Backend') {
            steps {
                dir('backend') {
                    sh 'npm install'
                    sh 'npm run build'
                    sh 'rm -rf node_modules' 
                }
            }
        }

        stage('Build Frontend') {
            steps {
                dir('frontend') {
                    sh 'npm install'
                    sh 'npm run build'
                }
            }
        }

        stage('Deploy') {
            steps {
                sh "./scripts/deploy_local.sh ${env.BUILD_NUMBER} ${env.WORKSPACE}"
            }
        }
    }
}
