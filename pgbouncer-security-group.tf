# Security group for PgBouncer + Postgres
resource "aws_security_group" "pgbouncer_sg" {
  name        = "pgbouncer-sg"
  description = "Allow Postgres & PgBouncer"
  vpc_id      = aws_vpc.main.id  # replace with your VPC ID if not using aws_vpc.main

  ingress {
    description = "PgBouncer"
    from_port   = 6432
    to_port     = 6432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Accept Connection From Webserver"
    from_port   = 6432
    to_port     = 6432
    protocol    = "tcp"
    security_groups  = [aws_security_group.webserver_sg.id]
  }


  ingress {
    description = "Accept Connection From Metabase + PGWeb"
    from_port   = 6432
    to_port     = 6432
    protocol    = "tcp"
    security_groups  = [aws_security_group.metabase_pgweb_sg.id]
  }

  ingress {
    description = "Accept Connection From ALB"
    from_port   = 6432
    to_port     = 6432
    protocol    = "tcp"
    security_groups  = [aws_security_group.alb_sg.id]
  }

        

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
