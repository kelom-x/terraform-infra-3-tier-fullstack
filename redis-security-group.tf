
# Security group to allow SSH + Redis
resource "aws_security_group" "redis_sg" {
  name        = "redis-sg"
  description = "Allow SSH and Redis"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # restrict in production
  }

  ingress {
    description      = "Allow 6379 from App SG"
    from_port        = 6379
    to_port          = 6379
    protocol         = "tcp"
    security_groups  = [aws_security_group.webserver_sg.id]
  }

  ingress {
    description      = "Allow 6379 from App SG"
    from_port        = 6379
    to_port          = 6379
    protocol         = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # restrict in production
  }


  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}




