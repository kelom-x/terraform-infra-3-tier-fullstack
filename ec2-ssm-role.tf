
resource "aws_iam_role" "webserver_role" {
  name = "ec2-webserver-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = {
    Name = "EC2 Webserver Role"
    Environment = "production"
  }
}


resource "aws_iam_role_policy_attachment" "webserver_ssm_core" {
  role       = aws_iam_role.webserver_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


resource "aws_iam_policy" "webserver_ssm_param_policy" {
  name        = "webserver-ssm-params-policy"
  description = "Allow EC2 to read only app-specific SSM parameters"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ]
        Resource = [
          "arn:aws:ssm:${var.aws_region}:${data.aws_caller_identity.current.account_id}:parameter/myapp/*"
        ]
      }
    ]
  })
}

# Attach the custom SSM policy to the webserver role
resource "aws_iam_role_policy_attachment" "webserver_ssm_param_attach" {
  role       = aws_iam_role.webserver_role.name
  policy_arn = aws_iam_policy.webserver_ssm_param_policy.arn
}


resource "aws_iam_instance_profile" "webserver_instance_profile" {
  name = "webserver-instance-profile"
  role = aws_iam_role.webserver_role.name
}