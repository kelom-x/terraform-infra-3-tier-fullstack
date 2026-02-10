variable "az_count" {
  description = "Number of AZs to cover in a given region"
  default     = "2"
}


variable "aws_region" {
  description = "The AWS region resources are created in"
  default     = "eu-west-1"
}


variable "account" {
  description = "Which AWS account to deploy to"
  type        = string
  default     = "new_corp"
}

variable "pgbouncer_ami" {
  default     = "ami-0360c520857e3138f"
  description = "AMI for the pgbouncer instance"
}


variable "pgbouncer_instance_type" {
  default     = "t3a.small"
  description = "Instance Type for the pgbouncer instance"
}


variable "pgbouncer_volume_size" {
  default     = 20
  description = "Volume size for the pgbouncer instance"
}



variable "postgress_ami" {
  default     = "ami-089f6a79b0e02648a"
  description = "AMI for the postgres instance"
}


variable "postgress_instance_type" {
  default     = "r6g.xlarge"
  description = "Instance Type for the postgres instance"
}


variable "postgress_volume_size" {
  default     = 200
  description = "Volume size for the postgres instance"
}


variable "webserver_ami" {
  default     = "ami-00411dded7037d536"
  description = "AMI for the webserver instance"
}


variable "webserver_instance_type" {
  default     = "c6g.xlarge"
  description = "Instance Type for the webserver instance"
}


variable "webserver_volume_size" {
  default     = 100
  description = "Volume size for the webserver instance"
}


variable "redis_ami" {
  default     = "ami-089f6a79b0e02648a"
  description = "AMI for the redis instance"
}


variable "metabase_ami" {
  default     = "ami-089f6a79b0e02648a"
  description = "AMI for the redis instance"
}


variable "redis_instance_type" {
  default     = "t4g.medium"
  description = "Instance Type for the redis instance"
}

variable "metabase_instance_type" {
  default     = "t4g.medium"
  description = "Instance Type for the redis instance"
}



variable "redis_volume_size" {
  default     = 50
  description = "Volume size for the redis instance"
}


variable "certificate_domain" {
  default = "example.app"
}

variable "efs_mount_point" {
  default = "/mnt/efs"
}



