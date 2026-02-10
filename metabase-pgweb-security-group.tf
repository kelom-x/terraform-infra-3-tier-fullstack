resource "aws_security_group" "metabase_pgweb_sg" {
  name        = "metebase-pgweb-sg"
  description = "Allow Metabase and PGWeb inbound traffic"
  vpc_id      = aws_vpc.main.id

  ingress {
    description      = "Allow 8081(pgweb) from ALB SG"
    from_port        = 8081
    to_port          = 8081
    protocol         = "tcp"
    security_groups  = [aws_security_group.alb_sg.id]
  }

  ingress {
    description      = "Allow 9090(metabase) from ALB SG"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    security_groups  = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
