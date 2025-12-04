# Task 3 - High Availability Setup

## What This Does
Creates ALB and Auto Scaling Group for high availability across 2 AZs.

## Resources Created
- VPC with public and private subnets
- Internet Gateway
- NAT Gateway
- Application Load Balancer
- Target Group
- Launch Template
- Auto Scaling Group (min:1, max:3, desired:2)
- Security Groups

## Traffic Flow
User -> ALB (public subnet) -> EC2 instances (private subnet)

## How to Run
```bash
terraform init
terraform apply
```

## How to Access
After terraform apply, copy the alb_dns from output and open in browser.

## Clean Up
```bash
terraform destroy
```
