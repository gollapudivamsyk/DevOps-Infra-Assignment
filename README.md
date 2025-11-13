Terraform EKS Infrastructure (Ecologo Assignment Krishna)
Overview:

This project provisions a highly optimized, production-ready Amazon EKS environment using Terraform.
The infrastructure uses ARM-based nodes, Spot instances, autoscaling, and follows best DevOps architectural practices.
This README explains:
 AWS resources used
EKS cluster architecture
Cost optimizations implemented
 Terraform module structure
 How components such as Autoscaler, HPA, Namespace, and S3 bucket fit into the design

1. Infrastructure Components
The following components are deployed using Terraform:
1. Amazon EKS Cluster
* Kubernetes Version: 1.33
* Private API endpoint enabled
* Public endpoint disabled (for security)
* Managed through Terraform with IAM roles for control plane + worker nodes
 2. Worker Nodes (Total: 4 Nodes)
Right-sized instance types:
* 2× On-Demand nodes → t4g.medium (ARM, low cost, high efficiency)
* 2× Spot nodes → t4g.medium (70% cheaper compute)
These nodes provide a reliable + cost-efficient compute layer.
 3. S3 Bucket
A dedicated S3 bucket is created to store:
* Uploaded files
* Documents and images
* Application artifacts
Versioning is enabled for safety.
 4. Namespace
A dedicated Kubernetes namespace is created:
my-application
This isolates workloads and follows a clean multi-environment design.
 5. Cluster Autoscaler
Cluster Autoscaler automatically:
* Adds nodes when pods can't be scheduled
* Removes under-utilized nodes
* Works with Spot + On-Demand node groups
Installed via Helm/YAML after cluster creation.
 6. Horizontal Pod Autoscaler (HPA)
Used at the application-level to scale pods based on:
* CPU
* Memory
* Custom metrics
HPA ensures apps scale under load even when node count changes.


Cost Optimization Techniques Implemented
The project includes multiple cost-saving strategies:
1. Use of ARM-based t4g.medium instances
Benefits:
* Cheaper than x86
* Higher performance per dollar
* Ideal for FastAPI/Node/Python apps
 2. Spot Node Group
* 70% cheaper compute
* Automatically replaced if interrupted
* Perfect for stateless workloads
3. Autoscaling (Cluster Autoscaler + HPA)
* Adds nodes only when required
* Removes idle nodes
* Works with Spot + On-Demand
4. Private VPC Networking
No NAT costs for worker nodes → minimized egress.
