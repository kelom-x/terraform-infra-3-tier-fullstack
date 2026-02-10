
## Introduction

This Terraform and Bash-based setup automates the deployment of a 3-tier full-stack application infrastructure on AWS. It includes:
 • VPC, subnets, routing, and NAT gateways for secure networking.
 • EC2 instances for PostgreSQL, PgBouncer, Redis, Metabase, webservers, and deployment nodes.
 • Elastic IPs and security groups to control inbound/outbound traffic.
 • IAM roles and policies for fine-grained access (SSM, S3, EC2).
 • Autoscaling groups with CloudWatch alarms for webserver scaling.
 • S3 bucket with server-side encryption for storing assets and environment files.
 • SSM Agent installation for remote management.
 • PM2 for Node.js process management.
 • Deployment of multiple frontend and backend applications from GitHub repositories with environment configuration pulled from S3.

The setup aims to automate provisioning, improve scalability, and maintain security best practices in an AWS environment.


## Architecture Diagram
![Architecture Diagram](three_tier_architecture.svg)



## Note 

default the resources in this terraform project will deploy to aws region us-east-1, change the default region in provider.ft


Prerequisites

Before running this deployment, ensure you have:

 1. AWS Account with sufficient permissions:
 • EC2, VPC, IAM, S3, Autoscaling, CloudWatch, ELB, and Route53.
 2. Terraform >= 1.3.0
 • AWS provider >= 4.0.0
 • Datadog provider (optional)
 3. AWS CLI configured locally or in CI/CD
 4. SSH Keypair for EC2 access
 5. SSM Parameters
 • GitHub token stored securely in AWS SSM Parameter Store.
 6. GitHub repositories
 • Frontend and backend applications.
 7. Basic knowledge of AWS networking, EC2, security groups, and IAM.
 8. a domain - (example.app)


<br>

[ec2-keys.tf](ec2-keys.tf) 
---

Creates an AWS EC2 SSH key pair called example-key.
Uploads the public key generated
Saves the private key to a .pem file on your local machine.
Sets secure permissions (0400), meaning only your user can read it.
Ensures the directory has proper permissions (0700).
This allows you to SSH into EC2 instances using the matching private key.

<br>

[alb-cert.tf](alb-cert.tf) 
---

Requests an SSL/TLS certificate from AWS Certificate Manager (ACM) to use with our Application Load Balancer (ALB).
AWS ACM issues a pending certificate
Once DNS validation succeeds, ACM automatically validates and issues the certificate.

<br>

[alb-security-groups.tf](alb-security-groups.tf)
---

Creates a security group for the Application Load Balancer (ALB) that allows public HTTP and HTTPS access, and allows all outbound traffic.

<br>

[alb.tf](alb.tf)
---

summary

 • Creates one public load balancer
 • Forces HTTP → HTTPS
 • Uses domain-based routing to send traffic to different applications running on different ports on EC2 instances
 • Monitors each service with health checks to ensure traffic only goes to healthy backends

detail


- Creates an AWS Application Load Balancer (ALB) that routes incoming HTTP requests to different backend services based on the requested hostname (domain).
- Creates a internet-facing Application Load Balancer
- Configures listeners
 • Port 80 (HTTP): Redirects all traffic to HTTPS (443) using a 301 redirect.
 • Port 443 (HTTPS): Uses an ACM SSL certificate and forwards traffic to a default target group (desktop).
- Creates multiple Target Groups
    Each target group represents a backend service running on a specific port:
        • desktop → port 3000
        • mobile → port 3003
        • admin → port 3004
        • metabase → port 9090
        • pgweb → port 8081
- Adds host-based routing rules
    Requests are routed based on the hostname:
        • app1.example.app → desktop service (3000)
        • app2.example.app → mobile service (3003)
        • app3.example.app → admin service (3004)
        • metabase.example.app → metabase (9090)
        • pgweb.example.app → pgweb (8081)
- Attaches EC2 instances to the target groups
 • webserver_ec2 serves desktop/mobile/admin apps
 • metabase_ec2 serves metabase and pgweb

<br>

[aurora-network.tf](aurora-network.tf)
---

- Creates private subnets for the database
 • Creates multiple private subnets (one per Availability Zone using count = var.az_count)
 • Each subnet:
 • Belongs to the main VPC
 • Uses calculated CIDR ranges
 • Does not assign public IPs (map_public_ip_on_launch = false)
 • Intended for secure database placement

- Creates an RDS subnet group using the above private subnets
 • Groups the created private RDS subnets
 • Aurora/RDS instances launched using this group will be placed inside those private subnets
 • Ensures multi-AZ database deployment capability

<br>

[aurora-security-group.tf](aurora-security-group.tf)
---

- creates Aurora RDS security groups (one per Availability Zone using count = var.az_count) and defines how the database can be accessed.
- Allows PostgreSQL access (TCP 5432) only from three specific security groups:
 • webserver_sg → application servers
 • metabase_pgweb_sg → analytics / admin tools (Metabase / pgweb)
 • pgbouncer_sg → connection pooler

<br>

[aurora.tf](aurora.tf)
---

This provisions an encrypted Aurora PostgreSQL Serverless v2 database, auto-scales capacity, keeps 14 days of backups, and exposes the endpoint and credentials for application use.

<br>

[datadog.tf](datadog.tf)
---

securely connects your AWS account to Datadog by creating an IAM role that Datadog can assume to monitor infrastructure, collect logs/metrics/traces, and run security posture checks, while automatically handling IAM policy size limits.

<br> 

[ec2-keys.tf](ec2-keys.tf)
---

automatically generates an SSH key, uploads the public key to AWS for EC2 access, and stores the private key on your local machine so you can SSH into instances.

<br> 

[ec2-ssm-role.tf](ec2-ssm-role.tf)
---

Creates IAM roles for EC2 instances to:
 • Communicate with AWS SSM (for management, patching, session access)
 • Read SSM parameters (configuration, secrets, etc.)
 • Be launched with an IAM role via an instance profile

<br>

[metabase-pgweb-ec2.tf](metabase-pgweb-ec2.tf)
---

launches a private EC2 instance, sets it up with Docker and Docker Compose, deploys Metabase and pgweb as containers, and ensures it runs automatically at system startup using systemd. It also enables SSM access so the instance can be managed remotely without exposing SSH to the internet.

<br>

[metabase-pgweb-security-group.tf](metabase-pgweb-security-group.tf)
---

defines a security group for Metabase and PGWeb EC2 instances.
restricts inbound traffic to the Metabase and PGWeb EC2 instance only from the application load balancer, while allowing unrestricted outbound traffic.
it ensures the services aren’t exposed directly to the internet.

<br>

[network.tf](network.tf)
---

sets up a basic multi-AZ VPC network architecture in AWS with public and private subnets, NAT gateways, and routing.
This configuration creates a multi-AZ VPC with:
 • Public subnets for internet-facing resources
 • Private subnets for internal resources
 • NAT gateways for private subnet outbound internet access
 • Proper routing tables for public and private subnets

<br>

[outputs.tf](outputs.tf)
---

defines Terraform outputs, which are values made available after terraform apply.

<br>

[pgbouncer-ec2.tf](pgbouncer-ec2.tf)
---

creates a public EC2 instance, installs PgBouncer, connects it to the Aurora PostgreSQL cluster, sets up authentication, and ensures PgBouncer runs on boot. It also installs SSM for remote management.

<br>

[pgbouncer-eip.tf](pgbouncer-eip.tf)
---

makes the PgBouncer EC2 instance reachable from the internet using a fixed public IP address.

<br>

[pgbouncer-security-group.tf](pgbouncer-security-group.tf)
---

allows PgBouncer to be accessed by anyone on the internet (0.0.0.0/0), by webserver, Metabase/PGWeb, and the ALB. It also allows unrestricted SSH access from anywhere, and all outbound traffic.

<br>

[postgres-ec2.tf](postgres-ec2.tf)
---

creates a public EC2 instance, installs PostgreSQL using a provided script, sets a randomly generated password, and makes the database accessible according to the attached security group.

<br>

[postgres-eip.tf](postgres-eip.tf)
----

makes the postgres EC2 instance reachable from the internet using a fixed public IP address.

<br>

[postgres-security-group.tf](postgres-security-group.tf)
----

ensures that the PostgreSQL instance can be accessed internally by the application, PgBouncer, and the VPC network. However, it exposes SSH to everyone on the internet and allows unrestricted outbound traffic.

<br>

[provider.tf](provider.tf)
----

sets up Terraform to manage AWS resources in us-east-1 and integrate with Datadog for monitoring. It defines which Terraform providers and versions are required and provides credentials for both AWS and Datadog.

<br>

[redis-ec2.tf](redis-ec2.tf)
-----

launches a public-facing EC2 instance with Redis installed, sets up SSM for remote management, encrypts storage, and assigns a static public IP for access.

<br>

[redis-security-group.tf](redis-security-group.tf)
-----

protects the Redis server while allowing SSH and app connections. it permits SSH from anywhere and Redis from both your app servers and the entire internet.

<br>

[s3.tf](s3.tf)
---

creates a private S3 bucket for assets with encryption and grants full read/write/delete access to a specific EC2 IAM role

<br>

[variables.tf](variables.tf)
----

configurable deployment parameters (AZ count, region, instance types, AMIs, volumes, domain, and EFS mount)

<br>

[webserver-autoscaling.tf](webserver-autoscaling.tf)
-----

manages webserver EC2 autoscaling, rolling updates, and CPU-based auto scaling.

<br>

[webserver-ec2.tf](webserver-ec2.tf)
-----

launches a publicly accessible webserver EC2 instance with a static IP, injects a Postgres password via user-data, and grants access to an S3 bucket.

<br>

[webserver-security-group.tf](webserver-security-group.tf)
-----

creates a security group for the webserver EC2 instances:

<br>

[webserver.sh](webserver.sh)
----

automates EC2 setup, app deployment from GitHub, environment config from S3, and process management via PM2

<br>

Recommendations
-----

[aurora.tf](aurora.tf)
---
- outputting the database passwords (output "aurora_password")
**Recommendation**: Use AWS Secrets Manager or parameter store

[datadog.tf](datadog.tf)
---
- Restrict regions if possible
        aws_regions {
            include_all = true
        }
- ensure External ID is not logged in CI output
- use Datadog’s “least-privilege” permission sets where available

[ec2-keys.tf](ec2-keys.tf)
---
- Private key stored in plaintext
**Recommendation**: Generate SSH keys outside Terraform, Reference only the public key

[pgbouncer-ec2.tf](pgbouncer-ec2.tf)
---
- Hardcoded database password
**Recommendation**: use SSM Parameter Store or Secrets Manager

[pgbouncer-security-group.tf](pgbouncer-security-group.tf)
---
- Risk of database brute force attacks or data leakage because PgBouncer is exposed to the internet
**Recommendation**: move PgBouncer to a private network, accessible only by the webserver or Should be restricted to trusted IPs

[postgres-ec2.tf](postgres-ec2.tf)
---
- PostgreSQL is running on a public subnet, its directly exposed to the internet
**Recommendation**: Move PostgreSQL to a private subnet and Restrict SSH access to trusted IPs or use SSM Session Manager

[postgres-security-group.tf](postgres-security-group.tf)
---
- SSH open to the internet.
**Recommendation**: restrict to trusted IPs or use SSM Session Manager

[provider.tf](provider.tf)
---
- Hardcoded Datadog API keys.
**Recommendation**: use environment variables or Terraform variables with sensitive = true

[redis-ec2.tf](redis-ec2.tf)
---
- Redis is exposed to the internet.
**Recommendation**: Move Redis to a private subnet. Use a private security group that only allows access from internal application servers
- Redis does not have authentication by default, can be exploited if exposed. 
**Recommendation**: Enable Redis authentication (requirepass) and optionally TLS.

[redis-security-group.tf](redis-security-group.tf)
---
- allows anyone on the internet SSH access
- allows anyone on the internet to access the Redis
**Recommendation**:
    - Remove the 0.0.0.0/0 rule for port 6379.
    - Move Redis to a private subnet.
    - Restrict SSH access to trusted IPs only.
    - Enable Redis AUTH and/or TLS for encryption.

[s3.tf](s3.tf)
---
- No public access block
- IAM role access is broad
**Recommendation**:
    - explicitly block public access
    - consider least privilege

[webserver-autoscaling.tf](webserver-autoscaling.tf)
---
- resources are currently in public subnets. 
**Recommendation**: use private subnets behind ALB with least-privilege IAM roles and encrypted volumes

[webserver-ec2.tf](webserver-ec2.tf)
---
- Public Subnet + EIP Exposes the EC2 instance directly to the internet
- SSH open to the internet
- Postgres password and S3 keys are injected via user_data. user_data can be read by anyone with EC2 instance access.
**Recommendation**:
    -   place an ALB in front of the webserver.
    -   use SSM Parameter Store / Secrets Manager for sensitive info instead of plain injection
    -   use SSM Session Manager instad of ssh

[webserver-security-group.tf](webserver-security-group.tf)
---
- SSH opened to the internet
- AAPanel port (28327) opened to the internet
**Recommendation**: restrict to a trusted IP range

[webserver.sh](webserver.sh)
---
- GitHub token exposure in URLs and open ports
**Recommendation**: Restrict SSH and app ports, use deploy keys instead of tokens in URLs, and enforce IAM least privilege for S3
