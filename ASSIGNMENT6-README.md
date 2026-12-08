
# Assignment 6 – End-to-End Multi-Stage Deployment Pipeline

## 1. Objective

Implemented an automated CI/CD pipeline using GitHub Actions, AWS ECR, CloudFormation, CodeDeploy and DynamoDB.

The pipeline automates testing, Docker image creation, vulnerability scanning, infrastructure provisioning, deployment and audit logging.

## 2. Architecture

GitHub Repository
       |
       v
GitHub Actions
       |
       v
Stage 1: Maven Build and Unit Tests
       |
       v
AWS Authentication using GitHub OIDC
       |
       v
Stage 2: Docker Build and Push to Amazon ECR
       |
       v
ECR Vulnerability Scan
       |
       v
Critical Vulnerability Security Gate
       |
       v
Stage 3: AWS CloudFormation
       |
       v
Stage 4: AWS CodeDeploy
       |
       v
EC2 Docker Container
       |
       v
DynamoDB Deployment Audit Log

## 3. Pipeline Stages

### Stage 1 – Build and Testing
- GitHub Actions checks out the source code.
- Java 17 is configured.
- Maven builds the application and executes unit tests.
- Pipeline stops if the build or tests fail.

### AWS Authentication
- GitHub Actions authenticates using OpenID Connect (OIDC).
- AWS IAM role: assignment6-github-actions-role.
- No long-lived AWS access keys are stored in GitHub.

### Stage 2 – Docker Build and ECR
- Builds a multi-stage Docker image.
- Pushes the image to Amazon ECR.
- Uses a unique image tag based on commit SHA, workflow run ID and run attempt.
- ECR image scanning is enabled on push.
- Pipeline waits for scan completion.
- Deployment is blocked if critical vulnerabilities are detected.

### Stage 3 – Infrastructure Provisioning
CloudFormation manages:
- ECR repository: assignment6-enterprise-app
- DynamoDB table: assignment6-deployment-audit

The workflow uses the existing CloudFormation stack.

### Stage 4 – Deployment
- Creates a deployment bundle.
- Uploads the bundle to Amazon S3.
- Starts deployment through AWS CodeDeploy.
- CodeDeploy deploys the Docker image to the existing Assignment 5 EC2 instance.
- The container is validated after deployment.

Deployment strategy: In-place, OneAtATime.

Note: The current environment uses one EC2 instance. This demonstrates deployment automation, but not multi-instance rolling deployment.

## 4. Audit Logging

DynamoDB table: assignment6-deployment-audit

The audit record captures:
- Deployment ID
- Git commit SHA
- Deployer
- Timestamp
- Build duration
- Deployment status
- Docker image URI

Successful deployment and simulated security-block events were verified in DynamoDB.

## 5. Security Gate Demonstration

A manual workflow input named simulate_critical was added.

When set to true:
- Pipeline completes the build and image scan.
- Security gate deliberately simulates a critical finding.
- Pipeline stops before CloudFormation and CodeDeploy.
- Audit record is written with status BLOCKED_SIMULATION.

This is a safe simulation. It does not inject an actual vulnerable image.

When set to false, the workflow uses the actual ECR scan findings to decide whether deployment can proceed.

## 6. Troubleshooting Runbook

| Issue | Cause | Resolution |
|---|---|---|
| OIDC AssumeRoleWithWebIdentity denied | IAM trust policy subject mismatch | Matched the GitHub OIDC subject claim and IAM trust policy |
| ECR Docker push returned 403 | Missing ECR permission | Added required ECR permissions, including BatchGetImage |
| CodeDeploy CreateDeployment denied | Missing RegisterApplicationRevision permission | Added the missing IAM action |
| ECR immutable tag conflict | Workflow rerun reused an image tag | Added GITHUB_RUN_ATTEMPT to the image tag |
| Critical vulnerability gate failed | Simulated critical finding | Confirmed deployment was blocked and audit record saved |

## 7. Validation Results

- Maven build and unit tests: Successful
- Docker image build: Successful
- ECR image push: Successful
- ECR vulnerability scan: Completed
- CloudFormation: Successful
- CodeDeploy: Successful
- EC2 Docker container: Executed successfully
- Application output: Payment successful
- DynamoDB audit logging: Verified
- Simulated critical vulnerability: Deployment blocked successfully

## 8. AWS Resources

| Resource | Name |
|---|---|
| ECR repository | assignment6-enterprise-app |
| CloudFormation stack | assignment6-infrastructure |
| DynamoDB table | assignment6-deployment-audit |
| S3 bucket | assignment6-deploy-bundles-847564369460-2026 |
| CodeDeploy application | assignment5-native-pipeline-application |
| CodeDeploy deployment group | assignment5-native-pipeline-deployment-group |
| IAM role | assignment6-github-actions-role |

## 9. Conclusion

Implemented an end-to-end CI/CD pipeline integrating GitHub Actions with AWS services.

The solution demonstrates automated testing, containerization, vulnerability scanning, infrastructure provisioning, deployment validation and deployment audit logging.
