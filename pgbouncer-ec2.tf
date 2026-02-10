
# EC2 Instance with PgBouncer
resource "aws_instance" "pgbouncer" {
  ami           = var.pgbouncer_ami # Ubuntu 24.04 LTS (check latest in your region)
  instance_type = var.pgbouncer_instance_type
  subnet_id     = aws_subnet.public[0].id  # Replace with your subnet
  key_name      = aws_key_pair.example.key_name
  vpc_security_group_ids = [aws_security_group.pgbouncer_sg.id]
  iam_instance_profile = aws_iam_instance_profile.webserver_instance_profile.name

  root_block_device {
    volume_size = var.pgbouncer_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
  }


  # Install PgBouncer using cloud-init
  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              
              mkdir /tmp/ssm
              cd /tmp/ssm
              wget https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/debian_amd64/amazon-ssm-agent.deb
              sudo dpkg -i amazon-ssm-agent.deb
              sudo systemctl start amazon-ssm-agent

              apt-get install -y pgbouncer

              # Stop PgBouncer to configure
              systemctl stop pgbouncer

              # Configure PgBouncer
              cat > /etc/pgbouncer/pgbouncer.ini <<EOL
              [databases]
              postgres = host=${aws_rds_cluster.aurora_postgres.endpoint} port=5432 dbname=postgres user=postgres password=Q3gZs4QczMvEBUwc

              [pgbouncer]
              listen_addr = 0.0.0.0
              listen_port = 6432
              auth_type = md5
              auth_file = /etc/pgbouncer/userlist.txt
              pool_mode = session
              max_client_conn = 100
              default_pool_size = 20
              ignore_startup_parameters = extra_float_digits
              EOL

              # Generate MD5 hash of password+username
              HASH=$(echo -n "auth_secretpgbouncer_authenticator" | md5sum | awk '{print $1}')

              # Write hashed password to userlist.txt
              echo "\"postgres\" \"md59e762326ad5801e828c059d6f0330dd9\"" > /etc/pgbouncer/userlist.txt

              # Secure permissions
              chown pgbouncer:pgbouncer /etc/pgbouncer/userlist.txt
              chmod 600 /etc/pgbouncer/userlist.txt

              # Fix permissions
              chown postgres:postgres /etc/pgbouncer/*

              # Enable and start
              systemctl enable pgbouncer
              systemctl start pgbouncer
              EOF

  tags = {
    Name = "pgbouncer-ec2"
  }
}

