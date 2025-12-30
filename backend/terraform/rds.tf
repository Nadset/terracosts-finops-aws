# --- CONFIGURATION RDS OPTIMISÉE (1 SEULE INSTANCE POUR LE FREE TIER) ---

resource "aws_db_instance" "db1" {
  identifier          = "database-1"
  engine              = "postgres"
  engine_version      = "17.6"
  instance_class      = "db.t4g.micro"
  allocated_storage   = 20
  storage_type        = "gp3"
  username            = "postgres"
  password            = "MonMotDePasseSecret123!"
  skip_final_snapshot = true
  publicly_accessible = false
  backup_retention_period = 1    # 👈 Active la sauvegarde (minimum 1 jour)
  backup_window           = "03:00-04:00" # Optionnel : définit une heure creuse
  copy_tags_to_snapshot   = true # 👈 Bonne pratique FinOps pour le suivi des coûts
  apply_immediately       = true
  tags = {
    Name        = "database-1" # Vérifie que c'est bien ce que tu veux
    Environment = "Dev"
    Owner       = "Nader Setayesh"
    Project     = "TerraCosts"
  }
}

# --- OUTPUTS CORRIGÉS ---

output "rds" {
  value = [aws_db_instance.db1.identifier]
}

output "rds_details" {
  value = {
    (aws_db_instance.db1.identifier) = {
      engine            = aws_db_instance.db1.engine
      allocated_storage = aws_db_instance.db1.allocated_storage
      storage_type      = aws_db_instance.db1.storage_type
      address           = aws_db_instance.db1.address
      endpoint          = aws_db_instance.db1.endpoint
      tags              = aws_db_instance.db1.tags_all
    }
  }
}
