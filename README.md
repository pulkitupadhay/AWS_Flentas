# AWS Assignment - Pulkit Upadhyay

This repo has my AWS assignment with Terraform code.

## Folder Structure
```
├── task2_ec2_static_website/   - EC2 with Nginx website
├── task3_ha_auto_scaling/      - Load Balancer + Auto Scaling
├── task4_billing_monitoring/   - Billing alerts
└── screenshots/                - AWS console screenshots
```

---

## Task 2: EC2 Static Website Hosting

### What I Did
I created an EC2 instance in a public subnet with Nginx installed to host my resume website. I made a VPC with internet gateway so the instance can be accessed from internet. Security group allows HTTP (port 80) for website access. I also disabled root SSH login for security.

### Steps to Deploy
```bash
cd task2_ec2_static_website
terraform init
terraform apply
```

### Screenshots

#### EC2 Instance
![EC2](screenshots/task2_ec2.png)

#### Security Group
![SG](screenshots/task2_sg.png)

#### Website
![Website](screenshots/task2_website.png)

---

## Task 3: High Availability + Auto Scaling

### What I Did
I created a highly available setup with Application Load Balancer (ALB) and Auto Scaling Group (ASG). The ALB is in public subnets and distributes traffic to EC2 instances in private subnets. ASG automatically creates 2 instances across 2 availability zones for high availability. NAT Gateway allows private instances to download updates.

### How Traffic Flows
```
User → Internet → ALB (public) → EC2 instances (private)
```

### Steps to Deploy
```bash
cd task3_ha_auto_scaling
terraform init
terraform apply
```

### Screenshots

#### ALB
![ALB](screenshots/task3_alb.png)

#### Target Group
![TG](screenshots/task3_tg.png)

#### Auto Scaling Group
![ASG](screenshots/task3_asg.png)

#### EC2 Instances
![EC2](screenshots/task3_ec2.png)

---

## Task 4: Billing & Cost Monitoring

### What I Did
I created a CloudWatch billing alarm that sends email when AWS bill goes above ₹100 (about $1.2 USD). I used SNS topic to send email alerts.

### Why Cost Monitoring is Important
- Beginners can forget to delete resources and get surprise bills
- AWS Free Tier has limits, crossing them costs money
- Helps track spending while learning AWS
- Prevents unexpected high bills

### What Causes High AWS Bills
- Forgetting to stop EC2 instances
- Unused Elastic IPs (they charge if not attached)
- NAT Gateways running unnecessarily
- Old EBS volumes and snapshots
- Load Balancers left running

### Steps to Deploy
```bash
cd task4_billing_monitoring
terraform init
terraform apply -var="email=your-email@example.com"
```
**Note:** Check your email and confirm the subscription after running terraform.

### Enable Free Tier Alerts (Manual)
1. Go to AWS Billing Console
2. Click Preferences
3. Enable "Receive Free Tier Usage Alerts"
4. Enter your email
5. Save

### Screenshots

#### Billing Alarm
![Alarm](screenshots/task4_alarm.png)

#### Free Tier Alerts
![FreeTier](screenshots/task4_freetier.png)

---

## How to Delete Everything
```bash
cd task2_ec2_static_website && terraform destroy
cd ../task3_ha_auto_scaling && terraform destroy
cd ../task4_billing_monitoring && terraform destroy
```

## GitHub Link
https://github.com/pulkitupadhay/AWS_Flentas

