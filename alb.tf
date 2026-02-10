resource "aws_lb" "alb" {
  name               = "webserver-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = aws_subnet.public[*].id
  tags = {
    Name = "application load balancer"
  }
}


resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}


resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn = aws_acm_certificate.alb_cert.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.desktop.arn
  }
}


resource "aws_lb_target_group" "desktop" {
  name     = "tg-desktop"
  port     = 3000
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  deregistration_delay = 300

  health_check {
    path                = "/"
    port                = "3000"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }
}


resource "aws_lb_target_group" "mobile" {
  name     = "tg-mobile"
  port     = 3003
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  deregistration_delay = 300

  health_check {
    path                = "/"
    port                = "3003"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }
}


resource "aws_lb_target_group" "admin" {
  name     = "tg-admin"
  port     = 3004
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  deregistration_delay = 300

  health_check {
    path                = "/"
    port                = "3004"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }
}


resource "aws_lb_target_group" "metabase" {
  name     = "metabase-tg"
  port     = 9090
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  deregistration_delay = 300

  health_check {
    path                = "/"
    port                = "9090"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }
}


resource "aws_lb_target_group" "pgweb" {
  name     = "pgweb-tg"
  port     = 8081
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  deregistration_delay = 300

  health_check {
    path                = "/"
    port                = "8081"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 10
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }
}


resource "aws_lb_listener_rule" "desktop" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 10

  condition {
    host_header {
      values = ["app1.example.app"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.desktop.arn
  }
}


resource "aws_lb_listener_rule" "mobile" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 15

  condition {
    host_header {
      values = ["app2.example.app"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mobile.arn
  }
}


resource "aws_lb_listener_rule" "rider" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 20

  condition {
    host_header {
      values = ["app3.example.app"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.admin.arn
  }
}


resource "aws_lb_listener_rule" "metabase" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 35

  condition {
    host_header {
      values = ["metabase.example.app"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.metabase.arn
  }
}


resource "aws_lb_listener_rule" "pgweb" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 40

  condition {
    host_header {
      values = ["pgweb.example.app"]
    }
  }

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.pgweb.arn
  }
}


resource "aws_lb_target_group_attachment" "metabase_attach" {
  target_group_arn = aws_lb_target_group.metabase.arn
  target_id        = aws_instance.metabase_ec2.id   # EC2 instance ID
  port             = 9090
}


resource "aws_lb_target_group_attachment" "pgweb_attach" {
  target_group_arn = aws_lb_target_group.pgweb.arn
  target_id        = aws_instance.metabase_ec2.id   # EC2 instance ID
  port             = 8081
}


resource "aws_lb_target_group_attachment" "desktop_attach" {
  target_group_arn = aws_lb_target_group.desktop.arn
  target_id        = aws_instance.webserver_ec2.id
  port             = 3000
}


resource "aws_lb_target_group_attachment" "mobile_attach" {
  target_group_arn = aws_lb_target_group.mobile.arn
  target_id        = aws_instance.webserver_ec2.id
  port             = 3003
}


resource "aws_lb_target_group_attachment" "admin_attach" {
  target_group_arn = aws_lb_target_group.admin.arn
  target_id        = aws_instance.webserver_ec2.id
  port             = 3004
}


