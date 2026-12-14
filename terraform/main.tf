terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "ap-southeast-1"
}

variable "public_key_path" {
  type    = string
  default = "~/.ssh/cs406-aws.pub"
}

variable "ssh_cidr" {
  type    = string
  default = "0.0.0.0/0"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd*/ubuntu-*-24.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "cs406" {
  key_name   = "cs406-aws"
  public_key = file(var.public_key_path)
}

resource "aws_security_group" "app" {
  name        = "cs406-app"
  description = "CS406 app: SSH in, Go service on 4444"

  ingress {
    description = "Go app"
    from_port   = 4444
    to_port     = 4444
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name   = "cs406-app"
    Cohort = "CS406BKK-2026"
    Owner  = "JedizR"
  }
}

resource "aws_instance" "app" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.cs406.key_name
  vpc_security_group_ids = [aws_security_group.app.id]

  tags = {
    Name   = "cs406-app"
    Cohort = "CS406BKK-2026"
    Owner  = "JedizR"
  }
}

output "public_ip" {
  value = aws_instance.app.public_ip
}