resource "aws_instance" "web" {
  ami           = "ami-068c0051b15cdb816"
  instance_type = "t3.micro"

  # On définit le volume DIRECTEMENT ici pour éviter les volumes "orphelins"
  root_block_device {
    volume_size           = 8
    volume_type           = "gp3" # Le plus économique et performant
    delete_on_termination = true  # Indispensable pour éviter le "Waste"
    
    tags = {
      Name        = "EBS-Web-Server"
      Project     = "TerraCosts"
      Environment = "Dev"
      Owner       = "Nader Setayesh"
    }
  }

  # Tags de l'instance
  tags = {
    Name        = "EC2-Web-Server"
    Project     = "TerraCosts"
    Environment = "Dev"
    Owner       = "Nader Setayesh"
  }
}
