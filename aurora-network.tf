resource "aws_db_subnet_group" "auarora_rds_subnet_group" {
  name       = "aurora-rds-subnet-group"
  subnet_ids = aws_subnet.aurora_rds_subnet_1[*].id
  tags = {
    Name = "aurora-rds-subnet-group"
  }
}


# Private Subnets Configuration
resource "aws_subnet" "aurora_rds_subnet_1" {
  count                   = var.az_count
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet( aws_vpc.main.cidr_block,  8, count.index + (var.az_count * 2))
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "aurora-rds-subnet-${count.index}"
  }
}