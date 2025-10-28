# create the vpc resource 
resource "aws_vpc" "traffic_zone_vpc" {
  cidr_block           = var.traffic_zone_vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true
  instance_tenancy     = "default"
  tags = {
    Name = "${var.environment_name}-tz-vpc"
  }
}

# create the subnets resources
resource "aws_subnet" "traffic_zone_vpc_public_subnet_a" {
  vpc_id                  = aws_vpc.traffic_zone_vpc.id
  cidr_block              = var.traffic_zone_vpc_public_subnet_a
  map_public_ip_on_launch = false
  availability_zone       = var.availability_zone_a
  tags = {
    Name = "${var.environment_name}-tz-vpc-public-subnet-a"
  }
}

resource "aws_subnet" "traffic_zone_vpc_public_subnet_b" {
  vpc_id                  = aws_vpc.traffic_zone_vpc.id
  cidr_block              = var.traffic_zone_vpc_public_subnet_b
  map_public_ip_on_launch = false
  availability_zone       = var.availability_zone_b

  tags = {
    Name = "${var.environment_name}-tz-vpc-public-subnet-b"
  }
}

# create the internet gateway resource
resource "aws_internet_gateway" "traffic_igw" {
  vpc_id = aws_vpc.traffic_zone_vpc.id
  tags = {
    Name = "${var.environment_name}-tz-vpc-public-subnets-igw"
  }
}

# create the route table resources
resource "aws_default_route_table" "traffic_zone_vpc_public_subnets_rt" {
  default_route_table_id = aws_vpc.traffic_zone_vpc.default_route_table_id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.traffic_igw.id
  }
  route {
    cidr_block                = aws_vpc.management_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_traffic_and_management_zones.id
  }
  route {
    cidr_block                = aws_vpc.identity_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_traffic_and_identity_zones.id
  }
  route {
    cidr_block                = aws_vpc.application_zone_vpc.cidr_block
    vpc_peering_connection_id = aws_vpc_peering_connection.vpc_peering_between_traffic_and_application_zones.id
  }
  tags = {
    Name = "${var.environment_name}-tz-public-subnets-rt"
  }
}

# associate route table into subnets
resource "aws_route_table_association" "traffic_zone_vpc_public_subnet_a_rt_association" {
  subnet_id      = aws_subnet.traffic_zone_vpc_public_subnet_a.id
  route_table_id = aws_default_route_table.traffic_zone_vpc_public_subnets_rt.id
}

resource "aws_route_table_association" "traffic_zone_vpc_public_subnet_b_rt_association" {
  subnet_id      = aws_subnet.traffic_zone_vpc_public_subnet_b.id
  route_table_id = aws_default_route_table.traffic_zone_vpc_public_subnets_rt.id
}

# use default nacl resource to controll the vpc level traffic
resource "aws_default_network_acl" "traffic_zone_vpc_nacl" {
  default_network_acl_id = aws_vpc.traffic_zone_vpc.default_network_acl_id
  subnet_ids = [
    aws_subnet.traffic_zone_vpc_public_subnet_a.id,
    aws_subnet.traffic_zone_vpc_public_subnet_b.id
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
    Name = "${var.environment_name}-tz-vpc-nacl"
  }
}

# vpc endpoints anf their security group 
resource "aws_default_security_group" "traffic_zone_vpce_sg" {
  vpc_id = aws_vpc.traffic_zone_vpc.id
  egress {
    description = "Allow all outbound traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name        = "${var.environment_name}-tz-vpce-sg"
    Description = "Security group for traffic zone vpc vpce resources allowing traffic to the aws rest api"
  }
}
# resource "aws_vpc_endpoint" "traffic_zone_vpc_ssm_vpce" {
#   vpc_id              = aws_vpc.traffic_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ssm"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.traffic_zone_vpc_public_subnet_a.id,
#     aws_subnet.traffic_zone_vpc_public_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.traffic_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-tz-vpc-ssm-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "traffic_zone_vpc_ssmmessages_vpce" {
#   vpc_id              = aws_vpc.traffic_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ssmmessages"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.traffic_zone_vpc_public_subnet_a.id,
#     aws_subnet.traffic_zone_vpc_public_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.traffic_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-tz-vpc-ssmmessages-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "traffic_zone_vpc_ec2messages_vpce" {
#   vpc_id              = aws_vpc.traffic_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.ec2messages"
#   vpc_endpoint_type   = "Interface"
#   private_dns_enabled = true
#   subnet_ids = [
#     aws_subnet.traffic_zone_vpc_public_subnet_a.id,
#     aws_subnet.traffic_zone_vpc_public_subnet_b.id
#   ]
#   security_group_ids = [
#     aws_default_security_group.traffic_zone_vpce_sg.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-tz-vpc-ec2messages-vpce"
#   }
# }
# resource "aws_vpc_endpoint" "traffic_zone_vpc_s3_gateway_vpce" {
#   vpc_id              = aws_vpc.traffic_zone_vpc.id
#   service_name        = "com.amazonaws.${data.aws_region.this_region.name}.s3"
#   vpc_endpoint_type   = "Gateway"
#   route_table_ids = [
#     aws_default_route_table.traffic_zone_vpc_public_subnets_rt.id
#   ]
#   tags = {
#     Name = "${var.environment_name}-tz-vpc-s3-gateway-vpce"
#   }
# }

# application load balancer  security group resources
resource "aws_security_group" "traffic_zone_alb_sg" {
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  name        = "${var.environment_name}-traffic-zone-apps-entrance-alb-sg"
  description = "Security group for ALB allowing traffic to the application load balancer"
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment_name}-tz-apps-entrance-alb-sg"
  }
}

# application load balancer resources
resource "aws_lb" "traffic_zone_alb" {
  name                                        = "${var.environment_name}-apps-entrance-traffic-alb"
  internal                                    = false
  load_balancer_type                          = "application"
  security_groups                             = [aws_security_group.traffic_zone_alb_sg.id]
  subnets                                     = [aws_subnet.traffic_zone_vpc_public_subnet_a.id, aws_subnet.traffic_zone_vpc_public_subnet_b.id]
  enable_deletion_protection                  = false
  drop_invalid_header_fields                  = true
  preserve_host_header                        = true
  enable_tls_version_and_cipher_suite_headers = true
  enable_xff_client_port                      = true
  # access_logs {
  #   bucket  = aws_s3_bucket.common_zone_log_bucket.id
  #   prefix  = "${var.environment_name}-apps-entrance-alb"
  #   enabled = true
  # }
  tags = {
    Name = "${var.environment_name}-apps-entrance-traffic-alb"
  }
}
resource "aws_lb_listener" "traffic_zone_alb_http_listener" {
  load_balancer_arn = aws_lb.traffic_zone_alb.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type = "redirect"
    redirect {
      protocol    = "HTTPS"
      port        = "443"
      status_code = "HTTP_301"
    }
  }
}
resource "aws_lb_listener" "traffic_zone_alb_https_listener" {
  load_balancer_arn = aws_lb.traffic_zone_alb.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = "arn:aws:acm:${data.aws_region.this_region.name}:${data.aws_caller_identity.this_account.account_id}:certificate/${var.aws_acm_id}"
  # Default action with 404 HTML response (single line)
  default_action {
    type = "fixed-response"
    fixed_response {
      status_code  = 404
      content_type = "text/html"
      message_body = "<!DOCTYPE html><html lang=\"en\"><head><meta charset=\"UTF-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\"><title>404 - Page Not Found</title><style>body {font-family: Arial, sans-serif; background-color: #fff; color: #333; display: flex; justify-content: center; align-items: center; height: 100vh; text-align: center; flex-direction: column;} h1 {font-size: 72px; font-weight: 700; color: #000; margin-bottom: 20px;} p {font-size: 20px; margin-bottom: 30px; color: #555;} @media (max-width: 600px) {h1 {font-size: 48px;} p {font-size: 16px;}}</style></head><body><h1>404</h1></body></html>"
    }
  }
}

resource "aws_lb_listener_rule" "redirect_to_error_domain" {
  listener_arn = aws_lb_listener.traffic_zone_alb_https_listener.arn
  priority     = 101
  action {
    type = "redirect"
    redirect {
      status_code = "HTTP_301"
      protocol    = "HTTPS"
      host        = var.error_domain_name
      path        = "/"
      query       = "#{query}"
      port        = "443"
    }
  }
  condition {
    host_header {
      values = [aws_lb.traffic_zone_alb.dns_name]
    }
  }
  tags = {
    "Name" = "${var.environment_name}-error-domain-rule"
  }
}
resource "aws_lb_target_group" "keycloak_alb_target_group" {
  name        = "${var.environment_name}-kc-instances-target-group"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  target_type = "ip"
  health_check {
    path                = "/health/ready"
    port                = 9000
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = 200
  }
}
resource "aws_lb_target_group_attachment" "keycloak_alb_target_group_attachement_a" {
  target_group_arn  = aws_lb_target_group.keycloak_alb_target_group.arn
  target_id         = aws_instance.identity_zone_keycloak_server_a.private_ip
  port              = 8080
  availability_zone = "all"
}
resource "aws_lb_target_group_attachment" "keycloak_alb_target_group_attachement_b" {
  target_group_arn  = aws_lb_target_group.keycloak_alb_target_group.arn
  target_id         = aws_instance.identity_zone_keycloak_server_b.private_ip
  port              = 8080
  availability_zone = "all"
}
resource "aws_lb_listener_rule" "keycloak_erp_domain_rule" {
  listener_arn = aws_lb_listener.traffic_zone_alb_https_listener.arn
  priority     = 103
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.keycloak_alb_target_group.arn
  }
  condition {
    host_header {
      values = [var.users_keycloak_domain_name, var.admin_keycloak_domain_name]
    }
  }
  tags = {
    "Name" = "${var.environment_name}-keycloak-domains-rule"
  }
}
resource "aws_lb_target_group" "prometheus_alb_target_group" {
  name        = "${var.environment_name}-prometheus-target-group"
  port        = 19090
  protocol    = "HTTP"
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  target_type = "ip"
  health_check {
    path                = "/-/healthy"
    port                = 19090
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = 200
  }
}
resource "aws_lb_target_group_attachment" "prometheus_alb_target_group_attachement_a" {
  target_group_arn  = aws_lb_target_group.prometheus_alb_target_group.arn
  target_id         = aws_instance.management_zone_prometheus_server_a.private_ip
  port              = 19090
  availability_zone = "all"
}
resource "aws_lb_listener_rule" "prometheus_erp_domain_rule" {
  listener_arn = aws_lb_listener.traffic_zone_alb_https_listener.arn
  priority     = 104
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.prometheus_alb_target_group.arn
  }
  condition {
    host_header {
      values = [var.prometheus_domain_name]
    }
  }
  tags = {
    "Name" = "${var.environment_name}-prometheus-domain-rule"
  }
}
resource "aws_lb_target_group" "grafana_alb_target_group" {
  name        = "${var.environment_name}-grafana-server-target-group"
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  target_type = "ip"
  health_check {
    path                = "/healthz"
    port                = 3000
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = 200
  }
}
resource "aws_lb_target_group_attachment" "grafana_alb_target_group_attachement_a" {
  target_group_arn  = aws_lb_target_group.grafana_alb_target_group.arn
  target_id         = aws_instance.management_zone_prometheus_server_a.private_ip
  port              = 3000
  availability_zone = "all"
}
resource "aws_lb_listener_rule" "grafana_erp_domain_rule" {
  listener_arn = aws_lb_listener.traffic_zone_alb_https_listener.arn
  priority     = 106
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.grafana_alb_target_group.arn
  }
  condition {
    host_header {
      values = [var.metrics_domain_name]
    }
  }
  tags = {
    "Name" = "${var.environment_name}-grafana-domain-rule"
  }
}

resource "aws_lb_target_group" "alerts_alb_target_group" {
  name        = "${var.environment_name}-alerts-server-target-group"
  port        = 19093
  protocol    = "HTTP"
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  target_type = "ip"
  health_check {
    path                = "/-/healthy"
    port                = 19093
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = 200
  }
}
resource "aws_lb_target_group_attachment" "alerts_alb_target_group_attachement_a" {
  target_group_arn  = aws_lb_target_group.alerts_alb_target_group.arn
  target_id         = aws_instance.management_zone_prometheus_server_a.private_ip
  port              = 19093
  availability_zone = "all"
}
resource "aws_lb_listener_rule" "alerts_erp_domain_rule" {
  listener_arn = aws_lb_listener.traffic_zone_alb_https_listener.arn
  priority     = 105
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alerts_alb_target_group.arn
  }
  condition {
    host_header {
      values = [var.alerts_domain_name]
    }
  }
  tags = {
    "Name" = "${var.environment_name}-alerts-domain-rule"
  }
}

# opensearch rule
resource "aws_lb_target_group" "logs_alb_target_group" {
  name        = "${var.environment_name}-logs-server-target-group"
  port        = 5601
  protocol    = "HTTP"
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  target_type = "ip"
  health_check {
    path                = "/app/login"
    port                = 5601
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = 200
  }
}
resource "aws_lb_target_group_attachment" "logs_alb_target_group_attachement_a" {
  target_group_arn  = aws_lb_target_group.logs_alb_target_group.arn
  target_id         = aws_instance.management_zone_opensearch_server_a.private_ip
  port              = 5601
  availability_zone = "all"
}
resource "aws_lb_listener_rule" "logs_erp_domain_rule" {
  listener_arn = aws_lb_listener.traffic_zone_alb_https_listener.arn
  priority     = 107
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.logs_alb_target_group.arn
  }
  condition {
    host_header {
      values = [var.logs_domain_name]
    }
  }
  tags = {
    "Name" = "${var.environment_name}-logs-domain-rule"
  }
}

# wazuh rule
resource "aws_lb_target_group" "wazuh_alb_target_group" {
  name        = "${var.environment_name}-wazuh-server-target-group"
  port        = 443
  protocol    = "HTTPS"
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  target_type = "ip"
  health_check {
    path                = "/app/login"
    port                = 443
    protocol            = "HTTPS"
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = 200
  }
}
resource "aws_lb_target_group_attachment" "wazuh_alb_target_group_attachement_a" {
  target_group_arn  = aws_lb_target_group.wazuh_alb_target_group.arn
  target_id         = aws_instance.management_zone_wazuh_server_a.private_ip
  port              = 443
  availability_zone = "all"
}
resource "aws_lb_listener_rule" "wazuh_erp_domain_rule" {
  listener_arn = aws_lb_listener.traffic_zone_alb_https_listener.arn
  priority     = 108
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.wazuh_alb_target_group.arn
  }
  condition {
    host_header {
      values = [var.events_domain_name]
    }
  }
  tags = {
    "Name" = "${var.environment_name}-events-domain-rule"
  }
}


# erp rule
resource "aws_lb_target_group" "erp_alb_target_group" {
  name        = "${var.environment_name}-erp-server-target-group"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  target_type = "ip"
  health_check {
    path                = "/"
    port                = 80
    protocol            = "HTTP"
    interval            = 5
    timeout             = 2
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = 200
  }
}
resource "aws_lb_target_group_attachment" "erp_alb_target_group_attachement_a" {
  target_group_arn  = aws_lb_target_group.erp_alb_target_group.arn
  target_id         = aws_instance.application_zone_erp_server_a.private_ip
  port              = 80
  availability_zone = "all"
}
resource "aws_lb_target_group_attachment" "erp_alb_target_group_attachement_b" {
  target_group_arn  = aws_lb_target_group.erp_alb_target_group.arn
  target_id         = aws_instance.application_zone_erp_server_b.private_ip
  port              = 80
  availability_zone = "all"
}
resource "aws_lb_listener_rule" "erp_erp_domain_rule" {
  listener_arn = aws_lb_listener.traffic_zone_alb_https_listener.arn
  priority     = 102
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.erp_alb_target_group.arn
  }
  condition {
    host_header {
      values = [var.bill_domain_name, var.clientview_domain_name, var.primary_erp_domain_name, var.secondary_erp_domain_name]
    }
  }
  tags = {
    "Name" = "${var.environment_name}-erp-domain-rule"
  }
}