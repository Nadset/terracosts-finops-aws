# rds.tf - Découverte read-only des instances RDS (attributs sûrs)

# Liste des identifiers RDS
data "aws_db_instances" "identifiers" {
  # Filtre optionnel si besoin
  # filter {
  #   name   = "engine"
  #   values = ["mysql", "postgres"]
  # }
}

# Récupère les détails de chaque instance RDS
data "aws_db_instance" "details" {
  for_each = toset(data.aws_db_instances.identifiers.instance_identifiers)

  db_instance_identifier = each.value
}

# Output simple pour run.sh → rds.json
output "rds" {
  description = "Liste des identifiants des instances RDS"
  value       = tolist(data.aws_db_instances.identifiers.instance_identifiers)
}

# Output détaillé avec attributs valides et sûrs
output "rds_details" {
  description = "Détails complets des instances RDS"
  value = {
    for id, instance in data.aws_db_instance.details :
    id => {
      engine              = instance.engine
      engine_version      = instance.engine_version
      db_instance_class   = instance.db_instance_class       # Nom correct
      allocated_storage   = instance.allocated_storage
      multi_az            = instance.multi_az
      storage_type        = instance.storage_type
      publicly_accessible = instance.publicly_accessible
      address             = instance.address
      port                = instance.port
      master_username     = instance.master_username         # Nom correct
      endpoint            = instance.endpoint
      # Attributs supplémentaires souvent disponibles
      availability_zone   = try(instance.availability_zone, null)
      backup_retention_period = try(instance.backup_retention_period, null)
      db_name             = try(instance.db_name, null)
    }
  }
}
