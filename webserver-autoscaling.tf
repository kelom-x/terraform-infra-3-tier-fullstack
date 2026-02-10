resource "aws_autoscaling_group" "webserver_asg" {
  name                 = "webserver-asg"
  desired_capacity     = 1
  max_size             = 2
  min_size             = 1
  vpc_zone_identifier  = aws_subnet.public[*].id
  health_check_grace_period  = 60
  health_check_type         = "ELB"
  default_instance_warmup = 60
  termination_policies = ["OldestInstance"]
  protect_from_scale_in        = true
  capacity_rebalance           = true
  wait_for_elb_capacity = 1
  
  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 100
      instance_warmup        = 60
      skip_matching              = true
      auto_rollback              = true
      scale_in_protected_instances = "Ignore"
    }
  }

  launch_template {
    id      = aws_launch_template.webserver.id
    version = "$Latest"
  }

  target_group_arns = [
    aws_lb_target_group.desktop.arn,
    aws_lb_target_group.mobile.arn,
    aws_lb_target_group.admin.arn,
    aws_lb_target_group.repdash_api.arn,
    aws_lb_target_group.repdash_proxy.arn,
  ]

  tag {
    key                 = "Name"
    value               = "webserver-asg"
    propagate_at_launch = true
  }


  lifecycle {
    create_before_destroy = false
  }
}


# Scaling Policy - Increase capacity
resource "aws_autoscaling_policy" "scale_out" {
  name                   = "scale-out-policy"
  autoscaling_group_name = aws_autoscaling_group.webserver_asg.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = 1   # Add 1 instance
  cooldown               = 300
  policy_type            = "SimpleScaling"
}

# Scaling Policy - Decrease capacity (optional)
resource "aws_autoscaling_policy" "scale_in" {
  name                   = "scale-in-policy"
  autoscaling_group_name = aws_autoscaling_group.webserver_asg.name
  adjustment_type        = "ChangeInCapacity"
  scaling_adjustment     = -1   # Remove 1 instance
  cooldown               = 300
  policy_type            = "SimpleScaling"
}

# CloudWatch Alarm for High CPU (scale out)
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "cpu-high-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 80
  datapoints_to_alarm = 3

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webserver_asg.name
  }

  alarm_description = "This metric monitors EC2 CPU and scales out when > 80%"
  alarm_actions     = [aws_autoscaling_policy.scale_out.arn]
}

# CloudWatch Alarm for Low CPU (scale in) - optional
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "cpu-low-alarm"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 50

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webserver_asg.name
  }

  alarm_description = "This metric monitors EC2 CPU and scales in when < 20%"
  alarm_actions     = [aws_autoscaling_policy.scale_in.arn]
}


resource "aws_autoscaling_lifecycle_hook" "terminate_wait" {
  name                   = "terminate-wait"
  autoscaling_group_name = aws_autoscaling_group.webserver_asg.name
  lifecycle_transition   = "autoscaling:EC2_INSTANCE_TERMINATING"
  heartbeat_timeout      = 900
  default_result         = "ABANDON"
  
}
