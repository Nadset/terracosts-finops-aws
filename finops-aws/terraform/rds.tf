# 1. La Ressource (Ce qui crée la base et génère des coûts)
resource "aws_db_instance" "db1" {
  allocated_storage    = 20
  storage_type         = "gp3"
  engine               = "postgres"
  engine_version       = "17.6"  # Version que tu utilisais
  instance_class       = "db.t4g.micro"
  identifier           = "terracosts-db-nader" # Nom unique
  username             = "postgres"
  password             = "TonMotDePasseSecret123" # À mettre en variable plus tard
  skip_final_snapshot  = true
  publicly_accessible  = false

  tags = {
    Name        = "database-1"
    Environment = "Dev"
    Owner       = "Nader Setayesh"
    Project     = "TerraCosts"
  }
}

# 2. Les Outputs (Pointent maintenant vers la resource ci-dessus)
output "rds" {
  value = [aws_db_instance.db1.identifier]
}

output "rds_details" {
  value = {
    (aws_db_instance.db1.identifier) = {
      engine            = aws_db_instance.db1.engine
      db_instance_class = aws_db_instance.db1.instance_class
      endpoint          = aws_db_instance.db1.endpoint
      status            = aws_db_instance.db1.status
      tags              = aws_db_instance.db1.tags
    }
  }
}
