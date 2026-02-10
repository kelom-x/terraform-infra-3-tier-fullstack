resource "aws_instance" "metabase_ec2" {
  ami           =  var.metabase_ami 
  instance_type = var.metabase_instance_type
  subnet_id     = aws_subnet.private[0].id
  key_name      = aws_key_pair.example.key_name
  vpc_security_group_ids = [aws_security_group.metabase_pgweb_sg.id]
  root_block_device {
    volume_size           = 100
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true
  }
  user_data = <<-EOF
  #!/bin/bash
  yum update -y

  sudo dnf install -y https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/linux_amd64/amazon-ssm-agent.rpm
  sudo systemctl enable amazon-ssm-agent
  sudo systemctl start amazon-ssm-agent

  sudo yum install libxcrypt-compat -y

  # Install Docker
  yum install -y docker
  sudo systemctl start docker
  sudo systemctl enable docker

  # Add ec2-user to docker group
  usermod -a -G docker ec2-user

  # Install Docker Compose
  COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest \
  | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')

  sudo curl -L "https://github.com/docker/compose/releases/download/$${COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
  chmod +x /usr/local/bin/docker-compose

  # Create directory for metabase
  mkdir -p /home/ec2-user/metabase
  chown ec2-user:ec2-user /home/ec2-user/metabase


  # Write docker-compose.yml
  cat <<EOT > /home/ec2-user/metabase/docker-compose.yml
  ${file("${path.module}/metabase-pgweb/docker-compose.yml")}
  EOT
  chown ec2-user:ec2-user /home/ec2-user/metabase/docker-compose.yml

  # Create startup script
  cat <<EOT > /home/ec2-user/start-metabase.sh
  #!/bin/bash
  cd /home/ec2-user/metabase
  docker-compose up -d
  EOT
  chown ec2-user:ec2-user /home/ec2-user/start-metabase.sh
  chmod +x /home/ec2-user/start-metabase.sh

  # Create systemd service to run start-metabase.sh at startup
  cat <<EOT > /etc/systemd/system/start-metabase.service
  [Unit]
  Description=Start metabase Docker Container
  After=network.target

  [Service]
  Type=simple
  User=ec2-user
  ExecStart=/home/ec2-user/start-metabase.sh
  Restart=on-failure

  [Install]
  WantedBy=multi-user.target
  EOT

  # Reload systemd and enable the service
  sudo systemctl daemon-reload
  sudo systemctl enable start-metabase.service

  # Optionally, start the service immediately
  sudo systemctl start start-metabase.service

  EOF
  tags = {
    Name = "metabase-pgweb"
  } 

}


