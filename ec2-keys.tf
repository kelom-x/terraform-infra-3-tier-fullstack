# Generate a new SSH keypair
resource "tls_private_key" "example" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Create AWS key pair with the public key
resource "aws_key_pair" "example" {
  key_name   = "example-key"
  public_key = tls_private_key.example.public_key_openssh
}

# Save the private key locally so you can SSH into EC2
resource "local_file" "private_key" {
  content              = tls_private_key.example.private_key_pem
  filename             = "${path.module}/example-key.pem"
  file_permission      = "0400"
  directory_permission = "0700"
}
