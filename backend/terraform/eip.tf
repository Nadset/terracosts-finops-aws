resource "aws_eip" "web_eip" {
  instance = aws_instance.web.id
  domain   = "vpc"

  tags = {
    Name        = "EIP-Web-Server"
    Project     = "TerraCosts"
    Environment = "Dev"
    Owner       = "Nader Setayesh"
  }
}
