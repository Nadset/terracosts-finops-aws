output "ec2" {
  value = {
    instance_id   = aws_instance.EC2-Web-Server.id
    instance_type = aws_instance.EC2-Web-Server.instance_type
    state         = aws_instance.EC2-Web-Server.instance_state
    tags          = aws_instance.EC2-Web-Server.tags
  }
}

output "ec2_details" {
  value = {
    id    = aws_instance.EC2-Web-Server.id
    type  = aws_instance.EC2-Web-Server.instance_type
    tags  = aws_instance.EC2-Web-Server.tags
  }
}

output "rds_details" {
  value = {
    endpoint = aws_db_instance.db1.endpoint
    status   = aws_db_instance.db1.status
  }
}

output "ebs" {
  # On récupère l'ID du volume attaché à l'instance
  value = aws_instance.EC2-Web-Server.root_block_device[0].volume_id
}
