resource "aws_instance" "webserver_ec2" {
  ami           = var.webserver_ami
  instance_type = var.webserver_instance_type
  key_name      = aws_key_pair.example.key_name
  vpc_security_group_ids = [aws_security_group.webserver_sg.id]
  subnet_id              = aws_subnet.public[0].id
  iam_instance_profile = aws_iam_instance_profile.webserver_instance_profile.name

  root_block_device {
    volume_size           = var.webserver_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
  }

  user_data_base64 = base64encode(templatefile("${path.module}/webserver.sh", {
    POSTGRES_PASSWORD   = random_password.rds_password.result, 
    aws_region          = var.aws_region, 
    new_corp_bucket       = aws_s3_bucket.new_corp_bucket.bucket, 
    new_corp_assets       = aws_s3_object.new_corp_assets.key
  }))
  
  tags = {
    Name = "Webserver-EC2"
  }
}




resource "aws_eip" "webserver_eip" {
  tags = {
    Name = "web-server-eip"
  }
}

# Associating the Elastic IP to the EC2 instance
resource "aws_eip_association" "webserver_eip_assoc" {
  instance_id   = aws_instance.webserver_ec2.id
  allocation_id = aws_eip.webserver_eip.id
}


resource "random_password" "rds_password" {
  length  = 16
  special = false
}


