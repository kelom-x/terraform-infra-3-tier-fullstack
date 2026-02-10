
resource "aws_rds_cluster" "aurora_postgres" {
  cluster_identifier      = "aurora-postgres-cluster"
  engine                  = "aurora-postgresql"
  engine_version          = "17.5"   
  database_name           = "postgres"
  master_username         = "postgres"
  master_password         = "${random_password.rds_password.result}"
  db_subnet_group_name    = aws_db_subnet_group.auarora_rds_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.aurora_rds_sg[0].id]
  backup_retention_period       = 14
  preferred_backup_window       = "02:00-03:00"
  preferred_maintenance_window  = "Sun:03:00-Sun:04:00"
  storage_encrypted       = true
  skip_final_snapshot = false
  final_snapshot_identifier = "aurora-postgres-final"
  monitoring_interval = 60
  
  
  serverlessv2_scaling_configuration {
    min_capacity = 2
    max_capacity = 6
  }

  tags = {
    Name = "aurora-postgres-cluster"
  }

  lifecycle {
    create_before_destroy = true
  }
}


resource "aws_rds_cluster_instance" "aurora_postgres_instance" {
  identifier         = "aurora-postgres-instance"
  cluster_identifier = aws_rds_cluster.aurora_postgres.id
  instance_class     = "db.serverless" 
  engine             = aws_rds_cluster.aurora_postgres.engine
  performance_insights_enabled          = true
  performance_insights_retention_period = 31
  publicly_accessible = false
  tags = {
    Name = "aurora-serverless-postgresDB"
  }
}


resource "random_password" "aurora_rds_password" {
  length  = 16
  special = false
}


output "aurora_endpoint" {
  value = aws_rds_cluster.aurora_postgres.endpoint
}


output "aurora_password" {
  value = "${random_password.rds_password.result}"
  sensitive = true
}

