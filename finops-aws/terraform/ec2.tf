resource "aws_instance" "EC2-Web-Server" {
  ami           = "ami-068c0051b15cdb816"
  instance_type = "t3.micro"

  # Tags pour l'instance elle-même
  tags = {
    Name        = "EC2-Web-Server"
    Environment = "Dev"
    Owner       = "Nader Setayesh"
    Project     = "TerraCosts"
  }

  # Crucial : Cela taguera automatiquement le disque dur (EBS) 
  # sans avoir besoin d'un fichier séparé ou d'IDs en dur
  volume_tags = {
    Name        = "EBS-Web-Server"
    Environment = "Dev"
    Project     = "TerraCosts"
  }
}
