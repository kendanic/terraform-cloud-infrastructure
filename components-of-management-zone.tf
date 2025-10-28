# create the vpc resource
resource "aws_vpc" "management_zone_vpc" {
  cidr_block           = var.management_zone_vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name = "${var.environment_name}-mz-vpc"
  }
}

# create the subnets resource
resource "aws_subnet" "management_zone_vpc_public_subnet_a" {
  vpc_id                  = aws_vpc.management_zone_vpc.id
  cidr_block              = var.management_zone_vpc_public_subnet_a
  availability_zone       = var.availability_zone_a
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment_name}-mz-vpc-public-subnet-a"
  }
}

resource "aws_subnet" "management_zone_vpc_public_subnet_b" {
  vpc_id                  = aws_vpc.management_zone_vpc.id
  cidr_block              = var.management_zone_vpc_public_subnet_b
  availability_zone       = var.availability_zone_b
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment_name}-mz-vpc-public-subnet-b"
  }
}

resource "aws_subnet" "management_zone_vpc_private_subnet_a" {
  vpc_id            = aws_vpc.management_zone_vpc.id
  cidr_block        = var.management_zone_vpc_private_subnet_a
  availability_zone = var.availability_zone_a
  tags = {
    Name = "${var.environment_name}-mz-vpc-private-subnet-a"
  }
}

resource "aws_subnet" "management_zone_vpc_private_subnet_b" {
  vpc_id            = aws_vpc.management_zone_vpc.id
  cidr_block        = var.management_zone_vpc_private_subnet_b
  availability_zone = var.availability_zone_b
  tags = {
    Name = "${var.environment_name}-mz-vpc-private-subnet-b"
  }
}

# create the igw resource
resource "aws_internet_gateway" "management_zone_vpc_igw" {
  vpc_id = aws_vpc.management_zone_vpc.id
  tags = {
    Name = "${var.environment_name}-mz-vpc-public-subnets-igw"
  }
}

# create the route table resource
resource "aws_default_route_table" "management_zone_vpc_public_subnets_rt" {
  default_route_table_id = aws_vpc.management_zone_vpc.default_route_table_id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.management_zone_vpc_igw.id
  }
  route {
    cidr_block                = aws_vpc.traffic_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_traffic_and_management_zones.id
  }
  route {
    cidr_block                = aws_vpc.application_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_management_and_application_zones.id
  }
  route {
    cidr_block                = aws_vpc.identity_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_management_and_identity_zones.id
  }
  tags = {
    Name = "${var.environment_name}-mz-vpc-public-subnets-rt"
  }
}

resource "aws_route_table" "management_zone_vpc_private_subnets_rt" {
  vpc_id = aws_vpc.management_zone_vpc.id
  route {
    cidr_block                = aws_vpc.traffic_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_traffic_and_management_zones.id
  }
  route {
    cidr_block                = aws_vpc.application_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_management_and_application_zones.id
  }
  route {
    cidr_block                = aws_vpc.identity_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_management_and_identity_zones.id
  }
  tags = {
    Name = "${var.environment_name}-mz-vpc-private-subnets-rt"
  }
}

# associate to public subnet
resource "aws_route_table_association" "management_zone_vpc_public_subnet_a" {
  subnet_id      = aws_subnet.management_zone_vpc_public_subnet_a.id
  route_table_id = aws_default_route_table.management_zone_vpc_public_subnets_rt.id
}

resource "aws_route_table_association" "management_zone_vpc_public_subnet_b" {
  subnet_id      = aws_subnet.management_zone_vpc_public_subnet_b.id
  route_table_id = aws_default_route_table.management_zone_vpc_public_subnets_rt.id
}

#  associate to private subnet
resource "aws_route_table_association" "management_zone_vpc_private_subnet_a" {
  subnet_id      = aws_subnet.management_zone_vpc_private_subnet_a.id
  route_table_id = aws_route_table.management_zone_vpc_private_subnets_rt.id
}

resource "aws_route_table_association" "management_zone_vpc_private_subnet_b" {
  subnet_id      = aws_subnet.management_zone_vpc_private_subnet_b.id
  route_table_id = aws_route_table.management_zone_vpc_private_subnets_rt.id
}

# use default nacl resource to controll the vpc level traffic
resource "aws_default_network_acl" "management_zone_vpc_nacl" {
  default_network_acl_id = aws_vpc.management_zone_vpc.default_network_acl_id
  subnet_ids = [
    aws_subnet.management_zone_vpc_public_subnet_a.id,
    aws_subnet.management_zone_vpc_public_subnet_b.id,
    aws_subnet.management_zone_vpc_private_subnet_a.id,
    aws_subnet.management_zone_vpc_private_subnet_b.id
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
    Name = "${var.environment_name}-mz-vpc-nacl"
  }
}

# vpc endpoints anf their security group 
resource "aws_default_security_group" "management_zone_vpce_sg" {
  vpc_id = aws_vpc.management_zone_vpc.id
  egress {
    description = "Allow all outbound traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name        = "${var.environment_name}-mz-vpce-sg"
    Description = "Security group for mgmt zone vpc vpce resources allowing traffic to the aws rest api"
  }
}
# resource "aws_vpc_endpoint" "management_zone_vpc_ssm_vpce" {
#   vpc_id              = aws_vpc.management_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ssm"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.management_zone_vpc_public_subnet_a.id,
#     aws_subnet.management_zone_vpc_public_subnet_b.id,
#     aws_subnet.management_zone_vpc_private_subnet_a.id,
#     aws_subnet.management_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.management_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-mz-vpc-ssm-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "management_zone_vpc_ssmmessages_vpce" {
#   vpc_id              = aws_vpc.management_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ssmmessages"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.management_zone_vpc_public_subnet_a.id,
#     aws_subnet.management_zone_vpc_public_subnet_b.id,
#     aws_subnet.management_zone_vpc_private_subnet_a.id,
#     aws_subnet.management_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.management_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-mz-vpc-ssmmessages-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "management_zone_vpc_ec2messages_vpce" {
#   vpc_id              = aws_vpc.management_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ec2messages"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.management_zone_vpc_public_subnet_a.id,
#     aws_subnet.management_zone_vpc_public_subnet_b.id,
#     aws_subnet.management_zone_vpc_private_subnet_a.id,
#     aws_subnet.management_zone_vpc_private_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.management_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-mz-vpc-ec2messages-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "management_zone_vpc_s3_gateway_vpce" {
#   vpc_id              = aws_vpc.management_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.s3"
#   vpc_endpoint_type   = "Gateway"
#   route_table_ids = [
#     aws_default_route_table.management_zone_vpc_public_subnets_rt.id,
#     aws_route_table.management_zone_vpc_private_subnets_rt.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-mz-vpc-s3-gateway-vpce"
#   }
# }

# create the elastic ip address for proxy
resource "aws_eip" "management_zone_proxy_server_eip" {
  domain = "vpc"
  tags = {
    Name = "${var.environment_name}-mz-proxy-servers-eip"
  }
}
# create the resources for apps
resource "aws_security_group" "management_zone_vpc_proxy_sg" {
  vpc_id      = aws_vpc.management_zone_vpc.id
  name        = "${var.environment_name}-mgmt-zone-proxy-instances-sg"
  description = "Security group for proxy instances allowing traffic to the internal servers"
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow the ssh traffic to take the ssh session"
  }
  ingress {
    cidr_blocks = [
      "10.104.0.0/16"
    ]
    from_port   = 19100
    protocol    = "tcp"
    to_port     = 19100
    description = "Allow the prometheus instance traffic to scrape the node exporter metrics"
  }
  ingress {
    cidr_blocks = [
      "10.101.0.0/16",
      "10.102.0.0/16",
      "10.103.0.0/16",
      "10.104.0.0/16"
    ]
    from_port   = 3128
    protocol    = "tcp"
    to_port     = 3128
    description = "Allow all zones instances squid inbound traffic to reach the internet"
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment_name}-mz-proxy-instances-sg"
  }
}

resource "aws_network_interface" "management_zone_proxy_server_a_nic" {
  subnet_id       = aws_subnet.management_zone_vpc_public_subnet_a.id
  private_ips     = ["10.104.1.99"]
  security_groups = [aws_security_group.management_zone_vpc_proxy_sg.id]
  description     = "This is network interface used to communicate the ${var.environment_name}-mz-proxy-instance-a instance"
  # attachment {
  #   instance     = aws_instance.management_zone_proxy_server_a.id
  #   device_index = 0
  # }
  tags = {
    Name = "${var.environment_name}-mz-proxy-instance-a-nic"
  }
}

resource "aws_instance" "management_zone_proxy_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.micro"
  # subnet_id              = aws_subnet.management_zone_vpc_public_subnet_a.id
  availability_zone      = var.availability_zone_a
  key_name               = "prd-rcms-common-key-pair"
  # vpc_security_group_ids = [aws_security_group.management_zone_vpc_proxy_sg.id]
  network_interface {
    network_interface_id = aws_network_interface.management_zone_proxy_server_a_nic.id
    device_index         = 0
  }

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-mz-proxy-instance-a-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-mz-proxy-instance-a"
  }
}
resource "aws_eip_association" "management_zone_vpc_eip_association" {
  instance_id   = aws_instance.management_zone_proxy_server_a.id
  allocation_id = aws_eip.management_zone_proxy_server_eip.id
}

# create the resources for prometheus
resource "aws_security_group" "management_zone_vpc_prometheus_sg" {
  vpc_id      = aws_vpc.management_zone_vpc.id
  name        = "${var.environment_name}-mz-prometheus-instances-sg"
  description = "Security group for prometheus instances allowing traffic to the internal servers"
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
    Name = "${var.environment_name}-mz-prometheus-instances-sg"
  }
}
resource "aws_instance" "management_zone_prometheus_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.medium"
  subnet_id              = aws_subnet.management_zone_vpc_private_subnet_a.id
  availability_zone      = var.availability_zone_a
  key_name               = "prd-rcms-common-key-pair"
  vpc_security_group_ids = [aws_security_group.management_zone_vpc_prometheus_sg.id]
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-mz-prometheus-instance-a-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-mz-prometheus-instance-a"
  }
}


# create the resources for syslog
resource "aws_security_group" "management_zone_vpc_syslog_sg" {
  vpc_id      = aws_vpc.management_zone_vpc.id
  name        = "${var.environment_name}-mz-syslog-instances-sg"
  description = "Security group for syslog instances accept the 514 traffic from all servers"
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
    Name = "${var.environment_name}-mz-syslog-instances-sg"
  }
}
resource "aws_instance" "management_zone_syslog_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.medium"
  subnet_id              = aws_subnet.management_zone_vpc_private_subnet_b.id
  availability_zone      = var.availability_zone_b
  key_name               = "prd-rcms-common-key-pair"
  vpc_security_group_ids = [aws_security_group.management_zone_vpc_syslog_sg.id]
  root_block_device {
    volume_size           = 100
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-mz-syslog-instance-b-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-mz-syslog-instance-b"
  }
}

# create the resources for opensearch
resource "aws_security_group" "management_zone_vpc_opensearch_sg" {
  vpc_id      = aws_vpc.management_zone_vpc.id
  name        = "${var.environment_name}-mz-opensearch-instances-sg"
  description = "Security group for opensearch instances accept the 514 traffic from syslog servers"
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
    Name = "${var.environment_name}-mz-opensearch-instances-sg"
  }
}
resource "aws_instance" "management_zone_opensearch_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.xlarge"
  subnet_id              = aws_subnet.management_zone_vpc_private_subnet_b.id
  availability_zone      = var.availability_zone_b
  key_name               = "prd-rcms-common-key-pair"
  vpc_security_group_ids = [aws_security_group.management_zone_vpc_opensearch_sg.id]
  root_block_device {
    volume_size           = 100
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-mz-opensearch-instance-b-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-mz-opensearch-instance-b"
  }
}

# create the resources for wazuh
resource "aws_security_group" "management_zone_vpc_wazuh_sg" {
  vpc_id      = aws_vpc.management_zone_vpc.id
  name        = "${var.environment_name}-mz-wazuh-instances-sg"
  description = "Security group for wazuh instances accept the traffic from wazuh agent servers"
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
    Name = "${var.environment_name}-mz-wazuh-instances-sg"
  }
}
resource "aws_instance" "management_zone_wazuh_server_a" {
  ami                    = "ami-005fc0f236362e99f"
  instance_type          = "t2.xlarge"
  subnet_id              = aws_subnet.management_zone_vpc_private_subnet_b.id
  availability_zone      = var.availability_zone_b
  key_name               = "prd-rcms-common-key-pair"
  vpc_security_group_ids = [aws_security_group.management_zone_vpc_wazuh_sg.id]
  root_block_device {
    volume_size           = 100
    volume_type           = "gp3"
    delete_on_termination = true
    iops                  = 3000
    tags = {
      Name = "${var.environment_name}-mz-wazuh-instance-b-root-disk"
    }
  }
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }
  tags = {
    Name = "${var.environment_name}-mz-wazuh-instance-b"
  }
}