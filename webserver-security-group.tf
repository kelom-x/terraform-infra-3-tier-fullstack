
resource "aws_security_group" "webserver_sg" {
  name        = "app-sg"
  description = "App SG"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # restrict in production
  }


  ingress {
    description      = "Allow 3000 from ALB SG"
    from_port        = 3000
    to_port          = 3004
    protocol         = "tcp"
    security_groups  = [aws_security_group.alb_sg.id]
  }

  ingress {
    description = "AAPanel"
    from_port   = 28327
    to_port     = 28327
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # restrict in production
  }

  

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

