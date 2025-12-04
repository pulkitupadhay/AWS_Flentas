# Task 2 - EC2 Static Website
# I am creating an EC2 instance to host my resume using Nginx

provider "aws" {
  region = "ap-south-1"
}

# VPC
resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "Pulkit_Upadhyay_VPC"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id
  tags = {
    Name = "Pulkit_Upadhyay_IGW"
  }
}

# Public Subnet
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.my_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "Pulkit_Upadhyay_Public_Subnet"
  }
}

# Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.my_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id
  }
  tags = {
    Name = "Pulkit_Upadhyay_RT"
  }
}

# Route Table Association
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# Security Group
resource "aws_security_group" "web_sg" {
  name        = "Pulkit_Upadhyay_SG"
  description = "Allow HTTP and SSH"
  vpc_id      = aws_vpc.my_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Pulkit_Upadhyay_SG"
  }
}

# EC2 Instance
resource "aws_instance" "web_server" {
  ami                    = "ami-0f58b397bc5c1f2e8"
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<-EOF
#!/bin/bash
yum update -y
amazon-linux-extras install nginx1 -y
systemctl start nginx
systemctl enable nginx

cat > /usr/share/nginx/html/index.html << 'HTMLEOF'
<!DOCTYPE html>
<html>
<head>
    <title>Pulkit Upadhyay - Resume</title>
    <style>
        body { font-family: Arial; margin: 50px; background: #f0f0f0; }
        .box { background: white; padding: 30px; border-radius: 10px; max-width: 600px; margin: auto; }
        h1 { color: #333; }
        h2 { color: #0066cc; }
    </style>
</head>
<body>
    <div class="box">
        <h1>Pulkit Upadhyay</h1>
        <p>AWS Learner</p>
        <h2>About Me</h2>
        <p>I am learning AWS and cloud computing. This is my first website on EC2!</p>
        <h2>Skills</h2>
        <p>AWS, Terraform, Linux, Nginx</p>
        <h2>Projects</h2>
        <p>1. EC2 Website Hosting</p>
        <p>2. Load Balancer Setup</p>
        <p>3. Billing Alerts</p>
        <p><small>Hosted on AWS EC2</small></p>
    </div>
</body>
</html>
HTMLEOF
EOF

  tags = {
    Name = "Pulkit_Upadhyay_WebServer"
  }
}

# Output
output "website_url" {
  value = "http://${aws_instance.web_server.public_ip}"
}
