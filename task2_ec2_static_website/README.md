# Task 2 - EC2 Static Website

## What This Does
Creates an EC2 instance with Nginx to host my resume website.

## Resources Created
- VPC
- Internet Gateway  
- Public Subnet
- Route Table
- Security Group (HTTP + SSH)
- EC2 Instance (t2.micro)

## How to Run
```bash
terraform init
terraform apply
```

## How to Access
After terraform apply, copy the website_url from output and open in browser.

## Clean Up
```bash
terraform destroy
```
