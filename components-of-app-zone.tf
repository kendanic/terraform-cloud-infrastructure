# create the application vpc resource
resource "aws_vpc" "application_zone_vpc" {
  cidr_block           = var.application_zone_vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name = "${var.environment_name}-az-vpc"
  }
}

# create the subnets resource
resource "aws_subnet" "application_zone_vpc_public_subnet_a" {
  vpc_id                  = aws_vpc.application_zone_vpc.id
  cidr_block              = var.application_zone_vpc_public_subnet_a
  availability_zone       = var.availability_zone_a
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment_name}-az-vpc-public-subnet-a"
  }
}
resource "aws_subnet" "application_zone_vpc_public_subnet_b" {
  vpc_id                  = aws_vpc.application_zone_vpc.id
  cidr_block              = var.application_zone_vpc_public_subnet_b
  availability_zone       = var.availability_zone_b
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment_name}-az-vpc-public-subnet-b"
  }
}
resource "aws_subnet" "application_zone_vpc_private_subnet_a" {
  vpc_id            = aws_vpc.application_zone_vpc.id
  cidr_block        = var.application_zone_vpc_private_subnet_a
  availability_zone = var.availability_zone_a
  tags = {
    Name = "${var.environment_name}-az-vpc-private-subnet-a"
  }
}
resource "aws_subnet" "application_zone_vpc_private_subnet_b" {
  vpc_id            = aws_vpc.application_zone_vpc.id
  cidr_block        = var.application_zone_vpc_private_subnet_b
  availability_zone = var.availability_zone_b
  tags = {
    Name = "${var.environment_name}-az-vpc-private-subnet-b"
  }
}

# create the igw resource
resource "aws_internet_gateway" "application_zone_vpc_igw" {
  vpc_id = aws_vpc.application_zone_vpc.id
  tags = {
    Name = "${var.environment_name}-az-vpc-public-subnets-igw"
  }
}

# create the route table resource
resource "aws_default_route_table" "application_zone_vpc_public_rt" {
  default_route_table_id = aws_vpc.application_zone_vpc.default_route_table_id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.application_zone_vpc_igw.id
  }
  route {
    cidr_block                = aws_vpc.management_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_management_and_application_zones.id
  }
  route {
    cidr_block                = aws_vpc.traffic_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_traffic_and_application_zones.id
  }
  tags = {
    Name = "${var.environment_name}-az-public-subnets-rt"
  }
}

resource "aws_route_table" "application_zone_vpc_private_rt" {
  vpc_id = aws_vpc.application_zone_vpc.id
  route {
    cidr_block                = aws_vpc.management_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_management_and_application_zones.id
  }
  route {
    cidr_block                = aws_vpc.traffic_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_traffic_and_application_zones.id
  }
  tags = {
    Name = "${var.environment_name}-az-private-subnets-rt"
  }
}

# associate to public subnet
resource "aws_route_table_association" "application_zone_vpc_public_subnet_a" {
  subnet_id      = aws_subnet.application_zone_vpc_public_subnet_a.id
  route_table_id = aws_default_route_table.application_zone_vpc_public_rt.id
}
resource "aws_route_table_association" "application_zone_vpc_public_subnet_b" {
  subnet_id      = aws_subnet.application_zone_vpc_public_subnet_b.id
  route_table_id = aws_default_route_table.application_zone_vpc_public_rt.id
}

#  associate to private subnet
resource "aws_route_table_association" "application_zone_vpc_private_subnet_a" {
  subnet_id      = aws_subnet.application_zone_vpc_private_subnet_a.id
  route_table_id = aws_route_table.application_zone_vpc_private_rt.id
}
resource "aws_route_table_association" "application_zone_vpc_private_subnet_b" {
  subnet_id      = aws_subnet.application_zone_vpc_private_subnet_b.id
  route_table_id = aws_route_table.application_zone_vpc_private_rt.id
}

# use default nacl resource to controll the vpc level traffic
resource "aws_default_network_acl" "application_zone_vpc_nacl" {
  default_network_acl_id = aws_vpc.application_zone_vpc.default_network_acl_id
  subnet_ids = [
    aws_subnet.application_zone_vpc_public_subnet_a.id,
    aws_subnet.application_zone_vpc_public_subnet_b.id,
    aws_subnet.application_zone_vpc_private_subnet_a.id,
    aws_subnet.application_zone_vpc_private_subnet_b.id
  ]
  ingress {
    protocol   = -1
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }
  egress {
    protocol   = -1
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }
  tags = {
    Name = "${var.environment_name}-az-vpc-nacl"
  }
}

# vpc endpoints anf their security group 
resource "aws_default_security_group" "application_zone_vpce_sg" {
  vpc_id = aws_vpc.application_zone_vpc.id
  egress {
    description = "Allow all outbound traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name        = "${var.environment_name}-az-vpce-sg"
    Description = "Security group for application zone vpc vpce resources allowing traffic to the aws rest api"
  }
}
# resource "aws_vpc_endpoint" "application_zone_vpc_ssm_vpce" {
#   vpc_id              = aws_vpc.application_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ssm"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.application_zone_vpc_public_subnet_a.id,
#     aws_subnet.application_zone_vpc_public_subnet_b.id,
#     aws_subnet.application_zone_vpc_private_subnet_a.id,
#     aws_subnet.application_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.application_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-appication-zone-vpc-ssm-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "application_zone_vpc_ssmmessages_vpce" {
#   vpc_id              = aws_vpc.application_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ssmmessages"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.application_zone_vpc_public_subnet_a.id,
#     aws_subnet.application_zone_vpc_public_subnet_b.id,
#     aws_subnet.application_zone_vpc_private_subnet_a.id,
#     aws_subnet.application_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.application_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-appication-zone-vpc-ssmmessages-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "application_zone_vpc_ec2messages_vpce" {
#   vpc_id              = aws_vpc.application_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ec2messages"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.application_zone_vpc_public_subnet_a.id,
#     aws_subnet.application_zone_vpc_public_subnet_b.id,
#     aws_subnet.application_zone_vpc_private_subnet_a.id,
#     aws_subnet.application_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.application_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-appication-zone-vpc-ec2messages-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "application_zone_vpc_s3_gateway_vpce" {
#   vpc_id              = aws_vpc.application_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.s3"
#   vpc_endpoint_type   = "Gateway"
#   route_table_ids = [
#     aws_default_route_table.application_zone_vpc_public_rt.id,
#     aws_route_table.application_zone_vpc_private_rt.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-appication-zone-vpc-s3-gateway-vpce"
#   }
# }
resource "aws_security_group" "application_zone_vpc_erp_app_sg" {
  vpc_id      = aws_vpc.application_zone_vpc.id
  name        = "${var.environment_name}-az-erp-instances-sg"
  description = "Security group for erp instances allowing traffic from the application load balancer"
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment_name}-az-erp-instances-sg"
  }
}

resource "aws_network_interface" "application_zone_erp_server_a_nic" {
  subnet_id       = aws_subnet.application_zone_vpc_private_subnet_a.id
  private_ips     = ["10.102.3.100"]
  security_groups = [aws_security_group.application_zone_vpc_erp_app_sg.id]
  description     = "This is network interface used to communicate the ${var.environment_name}-az-erp-instance-a instance"
  tags = {
    Name = "${var.environment_name}-az-erp-instance-a-nic"
  }
}

resource "aws_instance" "application_zone_erp_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.medium"
  availability_zone      = var.availability_zone_a
  key_name               = "prd-rcms-common-key-pair"
  network_interface {
    network_interface_id = aws_network_interface.application_zone_erp_server_a_nic.id
    device_index         = 0
  }
  root_block_device {
    volume_size           = 50
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-az-erp-instance-a-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-az-erp-instance-a"
  }
}

resource "aws_network_interface" "application_zone_erp_server_b_nic" {
  subnet_id       = aws_subnet.application_zone_vpc_private_subnet_b.id
  private_ips     = ["10.102.4.100"]
  security_groups = [aws_security_group.application_zone_vpc_erp_app_sg.id]
  description     = "This is network interface used to communicate the ${var.environment_name}-az-erp-instance-b instance"
  tags = {
    Name = "${var.environment_name}-az-erp-instance-b-nic"
  }
}
  
resource "aws_instance" "application_zone_erp_server_b" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.medium"
  availability_zone      = var.availability_zone_b
  key_name               = "prd-rcms-common-key-pair"
  network_interface {
    network_interface_id = aws_network_interface.application_zone_erp_server_b_nic.id
    device_index         = 0
  }
  root_block_device {
    volume_size           = 50
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-az-erp-instance-b-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-az-erp-instance-b"
  }
}

# Db server 
resource "aws_security_group" "application_zone_vpc_erp_db_sg" {
  vpc_id      = aws_vpc.application_zone_vpc.id
  name        = "${var.environment_name}-az-erp-db-instances-sg"
  description = "Security group for erp instances allowing traffic from the erp instances"
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment_name}-az-erp-db-instances-sg"
  }
}

resource "aws_network_interface" "application_zone_erp_db_server_a_nic" {
  subnet_id       = aws_subnet.application_zone_vpc_private_subnet_a.id
  private_ips     = ["10.102.3.101"]
  security_groups = [aws_security_group.application_zone_vpc_erp_db_sg.id]
  description     = "This is network interface used to communicate the ${var.environment_name}-az-erp-db-instance-a instance"
  tags = {
    Name = "${var.environment_name}-az-erp-db-instance-a-nic"
  }
}
resource "aws_instance" "application_zone_erp_db_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.medium"
  availability_zone      = var.availability_zone_a
  key_name               = "prd-rcms-common-key-pair"
  network_interface {
    network_interface_id = aws_network_interface.application_zone_erp_db_server_a_nic.id
    device_index         = 0
  }
  root_block_device {
    volume_size           = 75
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-az-erp-db-instance-a-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-az-erp-db-instance-a"
  }
}
resource "aws_network_interface" "application_zone_erp_db_server_b_nic" {
  subnet_id       = aws_subnet.application_zone_vpc_private_subnet_b.id
  private_ips     = ["10.102.4.101"]
  security_groups = [aws_security_group.application_zone_vpc_erp_db_sg.id]
  description     = "This is network interface used to communicate the ${var.environment_name}-az-erp-db-instance-b instance"
  tags = {
    Name = "${var.environment_name}-az-erp-db-instance-b-nic"
  }
}
  
resource "aws_instance" "application_zone_erp_db_server_b" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.medium"
  availability_zone      = var.availability_zone_b
  key_name               = "prd-rcms-common-key-pair"
  network_interface {
    network_interface_id = aws_network_interface.application_zone_erp_db_server_b_nic.id
    device_index         = 0
  }
  root_block_device {
    volume_size           = 75
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-az-erp-db-instance-b-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-az-erp-db-instance-b"
  }
}