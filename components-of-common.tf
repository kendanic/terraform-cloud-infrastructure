# create the common zone resources
resource "aws_s3_bucket" "common_zone_log_bucket" {
  bucket = "${var.environment_name}-activity-log-bucket"
  tags = {
    Name = "${var.environment_name}-activity-log-bucket"
  }
}

resource "aws_s3_bucket_versioning" "common_zone_log_bucket_versioning" {
  bucket = aws_s3_bucket.common_zone_log_bucket.id
  versioning_configuration {
    status = "Disabled"
  }
}

resource "aws_s3_bucket_policy" "common_zone_log_bucket_policy" {
  bucket = aws_s3_bucket.common_zone_log_bucket.bucket
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "logdelivery.elasticloadbalancing.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.common_zone_log_bucket.arn}/*"
      }
    ]
  })
}

# create the ec2 instance ssm server profile role
resource "aws_iam_role" "all_zone_ssm_instance_role" {
  name = "${var.environment_name}-ec2-ssm-session-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
  tags = {
    Name = "${var.environment_name}-ec2-ssm-session-role"
  }
}

# ssm policy attached into server profile
resource "aws_iam_policy_attachment" "ssm_policy_attachment" {
  name       = "${var.environment_name}-ec2-ssm-session-role-policy"
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  roles      = [aws_iam_role.all_zone_ssm_instance_role.name]
}

# create the backup s3 bucket to maintain the backup files
resource "aws_s3_bucket" "common_zone_backup_bucket" {
  bucket = "${var.environment_name}-common-zone-backup-bucket"
  tags = {
    Name = "${var.environment_name}-common-zone-backup-bucket"
  }
}

resource "aws_iam_policy" "common_zone_backup_bucket_policy" {
  name        = "${var.environment_name}-common-zone-backup-bucket-policy"
  description = "Custom policy granting S3 access to specific bucket"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = "s3:*",
        Resource = [
          "arn:aws:s3:::${aws_s3_bucket.common_zone_backup_bucket.bucket}",
          "arn:aws:s3:::${aws_s3_bucket.common_zone_backup_bucket.bucket}/*"
        ]
      }
    ]
  })
}

# backup s3 bucket policy attached into server profile
resource "aws_iam_policy_attachment" "s3_policy_attachment" {
  name       = "${var.environment_name}-common-zone-backup-bucket-policy"
  policy_arn = aws_iam_policy.common_zone_backup_bucket_policy.arn
  roles      = [aws_iam_role.all_zone_ssm_instance_role.name]
}

# vpc peering between traffic and management zones
resource "aws_vpc_peering_connection" "vpc_peering_between_traffic_and_management_zones" {
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  peer_vpc_id = aws_vpc.management_zone_vpc.id
  auto_accept = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }
  requester {
    allow_remote_vpc_dns_resolution = true
  }
  tags = {
    Name = "vpc peering between traffic and management zones"
  }
}

resource "aws_vpc_peering_connection" "vpc_peering_between_traffic_and_identity_zones" {
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  peer_vpc_id = aws_vpc.identity_zone_vpc.id
  auto_accept = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }
  requester {
    allow_remote_vpc_dns_resolution = true
  }
  tags = {
    Name = "vpc peering between traffic and identity zones"
  }
}

resource "aws_vpc_peering_connection" "vpc_peering_between_traffic_and_application_zones" {
  vpc_id      = aws_vpc.traffic_zone_vpc.id
  peer_vpc_id = aws_vpc.application_zone_vpc.id
  auto_accept = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }
  requester {
    allow_remote_vpc_dns_resolution = true
  }
  tags = {
    Name = "vpc peering between traffic and application zones"
  }
}

resource "aws_vpc_peering_connection" "vpc_peering_between_management_and_application_zones" {
  vpc_id      = aws_vpc.management_zone_vpc.id
  peer_vpc_id = aws_vpc.application_zone_vpc.id
  auto_accept = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }
  requester {
    allow_remote_vpc_dns_resolution = true
  }
  tags = {
    Name = "vpc peering between management and application zones"
  }
}

resource "aws_vpc_peering_connection" "vpc_peering_between_management_and_identity_zones" {
  vpc_id      = aws_vpc.management_zone_vpc.id
  peer_vpc_id = aws_vpc.identity_zone_vpc.id
  auto_accept = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }
  requester {
    allow_remote_vpc_dns_resolution = true
  }
  tags = {
    Name = "vpc peering between management and application zones"
  }
}

# create the route53 resource 
resource "aws_route53_zone" "common_zone_route53" {
  name = var.domain_name
  tags = {
    Name = var.domain_name
  }
}

resource "aws_route53_record" "route53_record_users_keycloak_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.users_keycloak_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_admin_keycloak_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.admin_keycloak_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_prometheus_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.prometheus_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_grafana_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.metrics_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_wazuh_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.events_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_opensearch_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.logs_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_rcms_primary_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.primary_erp_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_rcms_secondary_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.secondary_erp_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_rcms_bill_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.bill_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}

resource "aws_route53_record" "route53_record_rcms_client_view_domain" {
  zone_id = aws_route53_zone.common_zone_route53.zone_id
  name    = local.clientview_route53_record_name
  type    = "CNAME"
  ttl     = 60
  records = [aws_lb.traffic_zone_alb.dns_name]
}