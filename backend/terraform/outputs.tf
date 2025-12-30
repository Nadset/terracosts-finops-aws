output "ec2" {
  value = {
    (aws_instance.web.id) = {
      type  = aws_instance.web.instance_type
      az    = aws_instance.web.availability_zone
      state = aws_instance.web.instance_state
      tags  = aws_instance.web.tags_all
    }
  }
}

# --- NOUVEL OUTPUT EBS DÉTAILLÉ ---
#output "ebs_details" {
#  value = {
#    for v in data.aws_ebs_volume.details : v.id => {
#      type = v.volume_type
#      size = v.size
#      az   = v.availability_zone
#      tags = v.tags  # <--- C'EST CETTE LIGNE QUI VA DÉBLOQUER LES 2% !
#    }
#  }
#}
#
## On garde l'ancien pour la compatibilité si besoin
#output "ebs" {
#  value = data.aws_ebs_volumes.all.ids
#}

output "eip_public_ip" {
  description = "L'adresse IP publique de l'instance"
  value       = aws_eip.web_eip.public_ip
}

# Optionnel : Ajouter l'EIP dans les détails de l'EC2
output "ec2_details" {
  value = {
    id        = aws_instance.web.id
    public_ip = aws_eip.web_eip.public_ip
    # ... tes autres détails
  }
}
