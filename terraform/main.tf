terraform {
  required_version = ">=1.5.0"

  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-1"
  default_tags {
    tags = {
      project = "rami"
    }
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true

  owners = ["099720109477"]
  filter {
    name = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"]
  }

  filter {
    name = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_key_pair" "main" {
  key_name = "rami-key"
  public_key = file("~/.ssh/rami_ed25519.pub")
}

resource "aws_security_group" "main" {
  name = "rami-security"
  description = "Inbound SSH and Kubernetes API for the rami k8s host"

  ingress {
    description = "SSH ingress"
    from_port = 22
    to_port = 22
    cidr_blocks = var.ssh_allowed_cidrs
    protocol = "tcp"
  }

  ingress {
    description = "k8s api"
    from_port = 6443
    to_port = 6443
    cidr_blocks = var.k8s_api_allowed_cidrs
    protocol = "tcp"
  }

  ingress {
    description = "public HTTPS for the rami gateway"
    from_port = 443
    to_port = 443
    cidr_blocks = ["0.0.0.0/0"]
    protocol = "tcp"
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "ec2" {
  ami = data.aws_ami.ubuntu.id
  instance_type = "t4g.medium"
  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.main.id
  ]

  key_name = aws_key_pair.main.key_name

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  tags = {
    Name = "rami-k8s"
  }

  lifecycle {
    ignore_changes = [
      ami,
    ]
  }
}

resource "aws_eip" "main" {
  domain = "vpc"
  tags = {
    Name = "rami-eip"
  }
}

resource "aws_eip_association" "ec2_eip_assoc" {
  instance_id = aws_instance.ec2.id
  allocation_id = aws_eip.main.id
}

output "ec2_elastic_ip" {
  value = aws_eip.main.public_ip
}
