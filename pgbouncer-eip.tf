resource "aws_eip" "pgbouncer_ec2_eip" {
  tags = {
    Name = "PGBouncer-EC2-EIP"
  }
}

resource "aws_eip_association" "pgbouncer_eip_assoc" {
  instance_id   = aws_instance.pgbouncer.id
  allocation_id = aws_eip.pgbouncer_ec2_eip.id
}
