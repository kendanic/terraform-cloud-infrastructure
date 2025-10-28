# create the vpc resource
resource "aws_vpc" "identity_zone_vpc" {
  cidr_block           = var.identity_zone_vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name = "${var.environment_name}-iz-vpc"
  }
}

# create the  subnets resource
resource "aws_subnet" "identity_zone_vpc_private_subnet_a" {
  vpc_id            = aws_vpc.identity_zone_vpc.id
  cidr_block        = var.identity_zone_vpc_private_subnet_a
  availability_zone = var.availability_zone_a
  tags = {
    Name = "${var.environment_name}-iz-vpc-private-subnet-a"
  }
}
resource "aws_subnet" "identity_zone_vpc_private_subnet_b" {
  vpc_id            = aws_vpc.identity_zone_vpc.id
  cidr_block        = var.identity_zone_vpc_private_subnet_b
  availability_zone = var.availability_zone_b
  tags = {
    Name = "${var.environment_name}-iz-vpc-private-subnet-b"
  }
}

# create the route table resource
resource "aws_default_route_table" "identity_zone_vpc_private_rt" {
  default_route_table_id = aws_vpc.identity_zone_vpc.default_route_table_id
  route {
    cidr_block                = aws_vpc.traffic_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_traffic_and_identity_zones.id
  }
  route {
    cidr_block                = aws_vpc.management_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_management_and_identity_zones.id
  }
  tags = {
    Name = "${var.environment_name}-iz-vpc-private-subnets-rt"
  }
}

#  associate to private subnet
resource "aws_route_table_association" "identity_zone_vpc_private_subnet_a" {
  subnet_id      = aws_subnet.identity_zone_vpc_private_subnet_a.id
  route_table_id = aws_default_route_table.identity_zone_vpc_private_rt.id
}
resource "aws_route_table_association" "identity_zone_vpc_private_subnet_b" {
  subnet_id      = aws_subnet.identity_zone_vpc_private_subnet_b.id
  route_table_id = aws_default_route_table.identity_zone_vpc_private_rt.id
}

# use default nacl resource to controll the vpc level traffic
resource "aws_default_network_acl" "identity_zone_vpc_nacl" {
  default_network_acl_id = aws_vpc.identity_zone_vpc.default_network_acl_id
  subnet_ids = [
    aws_subnet.identity_zone_vpc_private_subnet_a.id,
    aws_subnet.identity_zone_vpc_private_subnet_b.id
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
    Name = "${var.environment_name}-iz-vpc-nacl"
  }
}

# vpc endpoints anf their security group 
resource "aws_default_security_group" "identity_zone_vpce_sg" {
  vpc_id = aws_vpc.identity_zone_vpc.id
  egress {
    description = "Allow all outbound traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name        = "${var.environment_name}-iz-vpce-sg"
    Description = "Security group for  application zone vpc vpce resources allowing traffic to the aws rest api"
  }
}
# resource "aws_vpc_endpoint" "identity_zone_vpc_ssm_vpce" {
#   vpc_id              = aws_vpc.identity_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ssm"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.identity_zone_vpc_private_subnet_a.id,
#     aws_subnet.identity_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.identity_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-iz-vpc-ssm-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "identity_zone_vpc_ssmmessages_vpce" {
#   vpc_id              = aws_vpc.identity_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ssmmessages"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.identity_zone_vpc_private_subnet_a.id,
#     aws_subnet.identity_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.identity_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-iz-vpc-ssmmessages-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "identity_zone_vpc_ec2messages_vpce" {
#   vpc_id              = aws_vpc.identity_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ec2messages"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.identity_zone_vpc_private_subnet_a.id,
#     aws_subnet.identity_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.identity_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-iz-vpc-ec2messages-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "identity_zone_vpc_sts_vpce" {
#   vpc_id              = aws_vpc.identity_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.sts"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.identity_zone_vpc_private_subnet_a.id,
#     aws_subnet.identity_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.identity_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-iz-vpc-sts-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "identity_zone_vpc_s3_gateway_vpce" {
#   vpc_id              = aws_vpc.identity_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.s3"
#   vpc_endpoint_type   = "Gateway"
#   route_table_ids = [
#     aws_default_route_table.identity_zone_vpc_private_rt.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-iz-vpc-s3-gateway-vpce"
#   }
# }

resource "aws_security_group" "identity_zone_vpc_keycloak_server_sg" {
  vpc_id      = aws_vpc.identity_zone_vpc.id
  name        = "${var.environment_name}-identity-zone-keycloak-instances-sg"
  description = "Security group for keycloak instances allowing traffic from the application load balancer"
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
    Name = "${var.environment_name}-iz-keycloak-instances-sg"
  }
}

# keycloak server information
resource "aws_instance" "identity_zone_keycloak_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.xlarge"
  subnet_id              = aws_subnet.identity_zone_vpc_private_subnet_a.id
  availability_zone      = var.availability_zone_a
  key_name               = "prd-rcms-common-key-pair"
  vpc_security_group_ids = [aws_security_group.identity_zone_vpc_keycloak_server_sg.id]
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-iz-keycloak-instance-a-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-iz-keycloak-instance-a"
  }
}

resource "aws_instance" "identity_zone_keycloak_server_b" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.xlarge"
  subnet_id              = aws_subnet.identity_zone_vpc_private_subnet_b.id
  availability_zone      = var.availability_zone_b
  key_name               = "prd-rcms-common-key-pair"
  vpc_security_group_ids = [aws_security_group.identity_zone_vpc_keycloak_server_sg.id]
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-iz-keycloak-instance-b-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-iz-keycloak-instance-b"
  }
}
resource "aws_security_group" "identity_zone_vpc_psql_server_sg" {
  vpc_id      = aws_vpc.identity_zone_vpc.id
  name        = "${var.environment_name}-identity-zone-psql-instances-sg"
  description = "Security group for psql instances allowing traffic from the keycloak server"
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
    Name = "${var.environment_name}-iz-psql-instances-sg"
  }
}
resource "aws_instance" "identity_zone_psql_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.xlarge"
  subnet_id              = aws_subnet.identity_zone_vpc_private_subnet_a.id
  availability_zone      = var.availability_zone_a
  key_name               = "prd-rcms-common-key-pair"
  vpc_security_group_ids = [aws_security_group.identity_zone_vpc_psql_server_sg.id]
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-iz-psql-instance-a-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-iz-psql-instance-a"
  }
}