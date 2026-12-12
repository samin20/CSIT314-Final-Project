
# CSIT 314 Final Project - Kubernetes Deployment

## Project Overview

This project deploys a Spring Boot web application, MySQL database, Jenkins server, and Nexus Repository Manager using Kubernetes and Minikube.

Jenkins checks out the source code from GitHub, runs Maven tests, builds a JAR file, archives the artifact, and uploads it to Nexus. The Spring Boot application runs in Kubernetes and connects to the MySQL database.

The project is adapted from the professor's gs-spring-boot reference project and Final Project Discussion.

## Required Software

- Docker Desktop
- Minikube
- kubectl
- Git and Git Bash
- Java JDK 17 or compatible newer version
- Maven or Maven Wrapper

## Initial Setup

Start Docker Desktop.

Configure JAVA_HOME to match your Java installation.

Build the Spring Boot application from the main project directory:

    mvnw.cmd clean package -DskipTests

Start Minikube:

    minikube start

Verify the cluster:

    kubectl get nodes

Before deploying MySQL, replace the placeholder passwords in mysql-secret.yaml with local project passwords. Do not upload actual passwords to GitHub.

## Task 1 - Jenkins Deployment

From the k8s_deployment_scripts directory:

    kubectl apply -f jenkins-deployment.yaml
    kubectl apply -f jenkins-service.yaml
    kubectl get deployment jenkins
    kubectl get pods
    kubectl get service jenkins

Access Jenkins:

    kubectl port-forward --address 127.0.0.1 service/jenkins 8083:8080

URL: http://127.0.0.1:8083

Retrieve the initial administrator password:

    kubectl exec deployment/jenkins -- cat /var/jenkins_home/secrets/initialAdminPassword

## Task 2 - Nexus Deployment

    kubectl apply -f nexus-deployment.yaml
    kubectl apply -f nexus-service.yaml
    kubectl get deployment nexus
    kubectl get pods
    kubectl get service nexus

Access Nexus:

    kubectl port-forward --address 127.0.0.1 service/nexus 8081:8081

URL: http://127.0.0.1:8081

Retrieve the initial administrator password:

    kubectl exec deployment/nexus -- cat /nexus-data/admin.password

The Maven repositories used are maven-releases and maven-snapshots.

## Task 3 - MySQL Deployment

Apply the required configuration and storage files:

    kubectl apply -f mysql-configmap.yaml
    kubectl apply -f mysql-secret.yaml
    kubectl apply -f mysql-pvc.yaml
    kubectl apply -f mysql-service.yaml
    kubectl apply -f mysql-deployment.yaml

Verify MySQL:

    kubectl get deployment mysql
    kubectl get pods
    kubectl get service mysql-service
    kubectl get pvc
    kubectl get secret mysql-secret

Database name: myappdb

Database username: myappuser

Database service: mysql-service:3306

## Task 4 - MySQL ConfigMap

    kubectl apply -f mysql-configmap.yaml
    kubectl get configmap
    kubectl describe configmap mysql-config

The ConfigMap stores the database name and username. Passwords are stored separately in a Kubernetes Secret, following the professor's Final Discussion.

## Task 5 - Jenkins Pipeline

The Jenkinsfile contains the following stages:

1. Checkout Source Code
2. Test
3. Build and Package
4. Archive Artifacts
5. Deploy to Nexus

Jenkins configuration:

- Maven installation name: 3.9.11
- Maven version: 3.9.11
- Nexus credential ID: nexus-credentials
- Credential type: Username with password
- Pipeline definition: Pipeline script from SCM
- SCM: Git
- Branch: */main
- Script path: Jenkinsfile

Use this project's public GitHub repository URL when configuring the pipeline.

Run Build Now and verify that the pipeline completes successfully.

The generated JAR is archived in Jenkins and uploaded to the maven-snapshots repository in Nexus.

Nexus Maven URL:

    http://nexus:8081/repository/maven-snapshots/

## Task 6 - Webapp Deployment

From the main project directory, build the container image:

    minikube image build -t spring-boot-manual:1 -f Dockerfile.manual .

Verify the image:

    minikube image ls

Enter the Kubernetes scripts directory:

    cd k8s_deployment_scripts

Deploy the application:

    kubectl apply -f webapp-deployment.yaml
    kubectl rollout status deployment/webapp
    kubectl get pods

Access the application:

    kubectl port-forward --address 127.0.0.1 deployment/webapp 8080:8080

URL: http://127.0.0.1:8080

Expected response: Greetings from Spring Boot!

Health endpoint:

    http://127.0.0.1:8080/actuator/health

Test MySQL connectivity using Windows CMD:

    curl -X POST http://127.0.0.1:8080/api/messages -H "Content-Type: application/json" -d "{\"content\":\"Final Project MySQL Test\"}"

    curl http://127.0.0.1:8080/api/messages

Verify the saved message directly in MySQL:

    kubectl exec deployment/mysql -- sh -c "MYSQL_PWD=$MYSQL_PASSWORD mysql -u $MYSQL_USER $MYSQL_DATABASE -e 'SELECT * FROM messages;'"

## Task 7 - Persistent Volume

    kubectl apply -f pv.yaml
    kubectl get pv

The static Persistent Volume provides 5 GiB of storage and uses the Retain reclaim policy.

The final-project-pv volume is available for use. MySQL uses its existing dynamically provisioned volume.

## Task 8 - Persistent Volume Claim

    kubectl apply -f mysql-pvc.yaml
    kubectl get pvc

The MySQL PVC requests 5 GiB of persistent storage and should have a Bound status.

## Task 9 - Kubernetes Service

    kubectl apply -f service.yaml
    kubectl get service webapp-service
    kubectl get endpoints webapp-service

Access the application through Minikube:

    minikube service webapp-service --url

Open the returned URL in a web browser.

## Task 10 - Automated Deployment Script

Build the Spring Boot JAR before running the deployment script.

Open Git Bash inside the k8s_deployment_scripts directory.

Run:

    bash deploy.sh

The script checks configuration files, starts Minikube, applies the Kubernetes resources, builds the webapp image, and verifies all deployments.

Expected final message:

    All deployments completed successfully!

## Network Policy

Apply and verify the provided network policy:

    kubectl apply -f network-policy.yaml
    kubectl get networkpolicy

## Container Images

- Jenkins: jenkins/jenkins:lts-jdk17
- Nexus: sonatype/nexus3:latest
- MySQL: mysql:8.4
- Java runtime: eclipse-temurin:17-jre
- Webapp: spring-boot-manual:1

## Application URLs

| Application | URL |
| --- | --- |
| Jenkins | http://127.0.0.1:8083 |
| Nexus | http://127.0.0.1:8081 |
| Spring Boot | http://127.0.0.1:8080 |
| Health Check | http://127.0.0.1:8080/actuator/health |
| Messages API | http://127.0.0.1:8080/api/messages |

Keep the corresponding port-forward commands running while accessing these URLs.

## Final Verification

    kubectl get pods
    kubectl get deployments
    kubectl get services
    kubectl get configmap
    kubectl get pv
    kubectl get pvc

Jenkins, Nexus, MySQL, and the Spring Boot webapp should be running.

## Shutdown

Stop Minikube:

    minikube stop

Quit Docker Desktop and shut down WSL:

    wsl --shutdown

Do not delete the Minikube cluster if you want to preserve the existing deployment environment.

