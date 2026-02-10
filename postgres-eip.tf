resource "aws_eip" "postgres_ec2_eip" {
  tags = {
    Name = "Postgres-EC2-EIP"
  }
}

resource "aws_eip_association" "postgres_eip_assoc" {
  instance_id   = aws_instance.postgress_ec2.id
  allocation_id = aws_eip.postgres_ec2_eip.id
}
