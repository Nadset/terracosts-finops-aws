resource "aws_ec2_tag" "ebs_tags" {
  for_each    = {
    "Project"     = "TerraCosts"
    "Environment" = "Dev"
    "Owner"       = "Nader Setayesh"
    "Name"        = "ebs-database-1"
  }
  resource_id = "vol-02c22141637d3456e" # Ton ID de volume
  key         = each.key
  value       = each.value
}
