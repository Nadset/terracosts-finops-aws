output "ec2" {
  value = {
    for id, i in data.aws_instance.details :
    id => {
      type  = i.instance_type
      state = i.instance_state
      az    = i.availability_zone
      tags  = i.tags
    }
  }
}

output "ebs" {
  value = data.aws_ebs_volumes.all.ids
}
