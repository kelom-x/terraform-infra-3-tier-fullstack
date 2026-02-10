
resource "aws_instance" "postgress_ec2" {
  ami           = var.postgress_ami  # Amazon Linux 2 AMI
  instance_type = var.postgress_instance_type
  key_name      = aws_key_pair.example.key_name
  vpc_security_group_ids = [aws_security_group.postgres_sg.id]
  subnet_id              = aws_subnet.public[0].id
  iam_instance_profile = aws_iam_instance_profile.webserver_instance_profile.name

  root_block_device {
    volume_size           = var.postgress_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
  }

  user_data = templatefile("${path.module}/install_postgres.sh", {
    POSTGRES_PASSWORD = random_password.rds_password.result
  })
  
  tags = {
    Name = "Postgres-EC2"
  }
}


resource "random_password" "rds_password" {
  length  = 16
  special = false
}




