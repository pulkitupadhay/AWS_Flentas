# Task 4 - Billing Monitoring

## What This Does
Creates CloudWatch billing alarm at ₹100 with email alerts.

## Resources Created
- SNS Topic
- Email Subscription
- CloudWatch Billing Alarm

## How to Run
```bash
terraform init
terraform apply -var="email=your-email@example.com"
```

## Important
- Check your email and confirm the SNS subscription after running terraform
- Billing alarms only work in us-east-1 region

## Enable Free Tier Alerts (Manual Step)
1. Go to AWS Billing Console
2. Click Billing Preferences
3. Enable "Receive Free Tier Usage Alerts"
4. Save

## Clean Up
```bash
terraform destroy -var="email=your-email@example.com"
```
