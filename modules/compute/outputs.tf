output "instance_ids" {
    type = map(string)
    value = {for az, instance in aws_instance.ec2_instances : az => instance.id}
}