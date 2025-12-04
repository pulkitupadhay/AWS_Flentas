# Task 3 - High Availability with Load Balancer and Auto Scaling
# This creates ALB and ASG for high availability

provider "aws" {
  region = "ap-south-1"
}

# VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags = { Name = "Pulkit_Upadhyay_HA_VPC" }
}

# Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = { Name = "Pulkit_Upadhyay_IGW" }
}

# Public Subnet 1
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true
  tags = { Name = "Pulkit_Upadhyay_Public_1" }
}

# Public Subnet 2
resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1b"
  map_public_ip_on_launch = true
  tags = { Name = "Pulkit_Upadhyay_Public_2" }
}

# Private Subnet 1 (EC2 instances will be here)
resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "ap-south-1a"
  tags = { Name = "Pulkit_Upadhyay_Private_1" }
}

# Private Subnet 2
resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "ap-south-1b"
  tags = { Name = "Pulkit_Upadhyay_Private_2" }
}

# Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "Pulkit_Upadhyay_Public_RT" }
}

resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# NAT Gateway for private subnets
resource "aws_eip" "nat" {
  domain = "vpc"
  tags = { Name = "Pulkit_Upadhyay_NAT_EIP" }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_1.id
  tags = { Name = "Pulkit_Upadhyay_NAT" }
}

# Private Route Table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
  tags = { Name = "Pulkit_Upadhyay_Private_RT" }
}

resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private.id
}

# Security Group for ALB
resource "aws_security_group" "alb_sg" {
  name   = "Pulkit_Upadhyay_ALB_SG"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "Pulkit_Upadhyay_ALB_SG" }
}

# Security Group for EC2
resource "aws_security_group" "ec2_sg" {
  name   = "Pulkit_Upadhyay_EC2_SG"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "Pulkit_Upadhyay_EC2_SG" }
}

# Application Load Balancer
resource "aws_lb" "alb" {
  name               = "Pulkit-Upadhyay-ALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [aws_subnet.public_1.id, aws_subnet.public_2.id]
  tags = { Name = "Pulkit_Upadhyay_ALB" }
}

# Target Group
resource "aws_lb_target_group" "tg" {
  name     = "Pulkit-Upadhyay-TG"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/"
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
  tags = { Name = "Pulkit_Upadhyay_TG" }
}

# ALB Listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

# Launch Template for ASG
resource "aws_launch_template" "lt" {
  name_prefix   = "Pulkit_Upadhyay_LT"
  image_id      = "ami-0f58b397bc5c1f2e8"
  instance_type = "t2.micro"

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.ec2_sg.id]
  }

  user_data = base64encode(<<-EOF
#!/bin/bash
yum update -y
amazon-linux-extras install nginx1 -y
systemctl start nginx
systemctl enable nginx
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
cat > /usr/share/nginx/html/index.html << HTMLEOF
<!DOCTYPE html>
<html>
<head><title>HA Website</title></head>
<body style="font-family:Arial; text-align:center; padding:50px;">
<h1>Pulkit Upadhyay</h1>
<h2>High Availability Setup</h2>
<p>This page is served from instance: $INSTANCE_ID</p>
<p>Using ALB + Auto Scaling Group</p>
</body>
</html>
HTMLEOF
EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = { Name = "Pulkit_Upadhyay_ASG_Instance" }
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "asg" {
  name                = "Pulkit_Upadhyay_ASG"
  desired_capacity    = 2
  max_size            = 3
  min_size            = 1
  target_group_arns   = [aws_lb_target_group.tg.arn]
  vpc_zone_identifier = [aws_subnet.private_1.id, aws_subnet.private_2.id]

  launch_template {
    id      = aws_launch_template.lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "Pulkit_Upadhyay_ASG_Instance"
    propagate_at_launch = true
  }
}

# Outputs
output "alb_dns" {
  value = aws_lb.alb.dns_name
}

output "website_url" {
  value = "http://${aws_lb.alb.dns_name}"
}
