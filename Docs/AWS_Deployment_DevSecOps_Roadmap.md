# RetailPulse AI — AWS Deployment and DevSecOps Roadmap

This is the implementation order for moving the already-containerized application from Docker Hub to AWS. It is intentionally a short guide without commands or Terraform code. Complete and verify each stage before moving to the next.

## Current starting point

- Frontend and backend Docker images have been built and pushed to Docker Hub.
- The application has been run locally with Docker Compose.
- Trivy is part of the planned security workflow; scan results should be reviewed before deployment.
- MongoDB Atlas and Databricks remain external services.

## Recommended sequence

### 1. Scan the published images with Trivy

Scan the backend and frontend images currently in Docker Hub. Review Critical and High findings, update vulnerable base images or dependencies where appropriate, and record any justified exceptions. Do not deploy an image with unresolved critical issues.

**Verify:** both images have scan results and a documented go/no-go decision.

### 2. Define the AWS network and access design

Decide the VPC CIDR, AWS Region, and two subnet CIDR ranges. For this single-EC2 learning deployment, place the application instance in a public subnet and use the second subnet as a reserved/future subnet. Route public internet traffic through an Internet Gateway. Avoid a NAT Gateway initially unless a private-subnet design requires it; NAT Gateways add ongoing cost.

Two subnets alone do not provide high availability. If an Application Load Balancer is added later, plan subnets in at least two Availability Zones and place the load balancer across them.

**Verify:** you can explain which subnet contains EC2, how inbound traffic reaches the application, and what the second subnet is for.

### 3. Provision foundational infrastructure with Terraform

Create and review Terraform configuration for the VPC, subnets, Internet Gateway, routes, security group, and required IAM role/policies. Keep configuration reusable and avoid embedding credentials in Terraform files or state.

**Verify:** review the planned changes before applying them, then confirm the AWS resources match the intended network design.

### 4. Prepare secure runtime configuration

Store backend secrets and configuration in AWS Systems Manager Parameter Store (`SecureString`) or Secrets Manager. Attach a least-privilege IAM instance role to EC2 so the application/deployment process can retrieve only the required values. Do not put `.env` files or secret values in Docker images, source control, or public EC2 user data.

Allow the EC2 instance's outbound connection to MongoDB Atlas and Databricks, and configure Atlas Network Access for the EC2 egress IP as needed.

**Verify:** the instance role can read only the intended parameters, and no secret is exposed in the image or deployment logs.

### 5. Provision and secure the EC2 host

Use Terraform to create a small, cost-appropriate EC2 instance with a supported operating system, an instance profile, and the required storage. Configure it as an AWS Systems Manager managed node so you can administer it without exposing SSH to the public internet.

Limit inbound access to the intended web entry point. Do not expose the FastAPI container port, MongoDB, or monitoring ports publicly. Add HTTPS when a domain and TLS endpoint are ready.

**Verify:** connect to the host through Systems Manager, confirm Docker is available, and confirm the security group has only the required inbound rules.

### 6. Deploy the Docker Hub images manually

First deploy the existing image tags on EC2 with the frontend and backend on a private Docker network. Configure the frontend's Nginx API proxy to reach FastAPI by its Compose service name. Supply backend configuration securely at runtime.

**Verify:** load the public frontend, call the API through the frontend proxy, check application logs, and test Databricks and MongoDB connectivity. Keep the backend port private.

### 7. Configure CloudWatch monitoring

Send EC2 system and application/container logs to CloudWatch. Create a small initial set of alarms for instance health and resource pressure, then add application-specific signals that help diagnose failed API requests and unavailable dependencies. Review retention and alarm costs.

**Verify:** generate a test log entry, confirm it appears in the expected log group, and confirm alarms are configured with useful thresholds and notifications.

### 8. Build the Jenkins CI/CD pipeline

Start by automating validation and delivery of the working manual deployment. Keep Docker Hub and AWS credentials in Jenkins' protected credential store, not in the repository or pipeline output. Initially, Jenkins can run on your existing machine; use Systems Manager for deployment access instead of opening SSH for Jenkins.

Recommended pipeline stages:

1. Checkout the reviewed source revision.
2. Run backend tests, frontend build, and lint.
3. Build versioned frontend and backend images.
4. Run Trivy scans and fail the pipeline for the agreed severity threshold.
5. Push approved images to Docker Hub using immutable version tags.
6. Trigger the EC2 deployment through Systems Manager.
7. Run a deployment smoke check and report success or failure.

**Verify:** a failed test or scan blocks publication/deployment; a successful run deploys the exact image tags created by that run and can be traced to its source revision.

### 9. Add Terraform validation to delivery

After manual Terraform provisioning is understood and stable, add formatting, validation, and an infrastructure security scan to Jenkins. Require review of infrastructure changes before applying them. Keep Terraform state protected and backed up.

**Verify:** invalid or risky infrastructure changes are caught before they can alter AWS resources.

### 10. Review operations and control costs

Document how to redeploy or roll back to a previous image tag, inspect logs, and recover the instance. Stop or remove resources when they are not needed, while checking for continuing charges such as storage, public IPv4 addresses, log ingestion, and networking.

**Verify:** the project has a tested recovery path and a cleanup checklist.

## Target delivery flow

```text
Code change
  -> Jenkins tests and builds
  -> Trivy scans images
  -> approved versioned images pushed to Docker Hub
  -> Jenkins triggers Systems Manager deployment
  -> EC2 runs the containers
  -> CloudWatch receives logs and alarms on operational issues
```

## Important scope notes

- Keep the first deployment to one EC2 instance; it is a learning/demo environment and is not highly available.
- Do not add Kubernetes or a NAT Gateway unless a concrete requirement justifies their complexity and cost.
- Restrict public inbound access; never use `0.0.0.0/0` for SSH or for MongoDB Atlas access.
- Use separate, least-privilege identities for EC2 and Jenkins.
- Keep Databricks warehouse availability, Atlas network allowlisting, API secrets, and Docker Hub image visibility in mind during deployment.
- Treat the images already pushed to Docker Hub as release candidates until they have been scanned and the findings reviewed.
