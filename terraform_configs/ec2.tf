# Security Group for SSH access
resource "aws_security_group" "ssh" {
  name        = "ssh-${var.student_id}"
  description = "SSH from my IP"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ssh-${var.student_id}"
  }
}

# Use Amazon Linux 2 x86_64 (compatible with t2.*)
data "aws_ami" "al2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# EC2 instance resource definition
resource "aws_instance" "web" {
  ami                         = data.aws_ami.al2.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.ssh.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  # (Optional but recommended) Enforce IMDSv2 only
  metadata_options {
    http_tokens = "required"
  }

  # (Optional) Root volume size/type tweaks
  # root_block_device {
  #   volume_size = 8
  #   volume_type = "gp3"
  # }

  tags = {
    Name    = "ec2-${var.student_id}"
    Project = "PROG8870-Jithin-IAC"
  }
}
