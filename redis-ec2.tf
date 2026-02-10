# EC2 instance with Redis installed
resource "aws_instance" "redis_server" {
  ami           = var.redis_ami  # Amazon Linux 2 AMI
  instance_type = var.redis_instance_type
  key_name      = aws_key_pair.example.key_name
  subnet_id     = aws_subnet.public[0].id
  vpc_security_group_ids = [aws_security_group.redis_sg.id]
  iam_instance_profile = aws_iam_instance_profile.webserver_instance_profile.name

  root_block_device {
    volume_size           = var.redis_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }

  user_data = <<-EOF
              #!/bin/bash
              sudo yum update -y
              cd /tmp
              sudo dnf install -y https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/linux_amd64/amazon-ssm-agent.rpm
              sudo systemctl enable amazon-ssm-agent
              sudo systemctl start amazon-ssm-agent
              sudo dnf install redis6 -y
              sudo systemctl start redis6
              sudo systemctl enable redis6
              EOF

  tags = {
    Name = "Redis-Server"
  }
}

resource "aws_eip" "redis_eip" {
  tags = {
    Name = "redis-server-eip"
  }
}

# Associating the Elastic IP to the EC2 instance
resource "aws_eip_association" "redis_eip_assoc" {
  instance_id   = aws_instance.redis_server.id
  allocation_id = aws_eip.redis_eip.id
}


