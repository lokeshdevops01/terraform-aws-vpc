output "ec2_public_ip" {
  value = aws_instance.ec2_instance.public_ip
}
output "ec2_instance_id" {
  value = aws_instance.ec2_instance.id
}
output "vpc_id" {
  value = aws_vpc.vpc_tf.id
}
output "public_subnet_id" {
  value = aws_subnet.public_subnet.id
}
output "private_subnet_id" {
  value = aws_subnet.private_subnet.id
}
output "nat_eip" {
  value = aws_eip.nat_eip.public_ip
}