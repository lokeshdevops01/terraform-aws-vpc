variable "vpc_cidr" {
  description = "CIDR block for VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for public subnet"
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR block for private subnet"
  default     = "10.0.2.0/24"
}

variable "ami_id" {
  description = "AMI ID for EC2 instance"
  default     = "ami-0b6d9d3d33ba97d99"
}

variable "instance_type" {
  description = "instance type for ec2 instance"
  default     = "t3.micro"
}

variable "availability_zone" {
  description = "availability zone for the subnet"
  default     = "us-east-1a"
}

variable "key_name" {
  description = "name of the ssh key pair"
  default     = "k8s"
}