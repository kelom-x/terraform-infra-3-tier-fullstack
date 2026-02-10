output "alb_dns_name" {
  value = aws_lb.alb.dns_name
}

output "ssh_private_key_path" {
  value = local_file.private_key.filename
}


output "pgbouncer_ec2_public_ip" {
  value = aws_instance.pgbouncer.public_ip
}

