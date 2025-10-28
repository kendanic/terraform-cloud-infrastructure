# create the variables which is require for terrafrom
variable "environment_name" {
  type        = string
  description = "The name of the environment for this deployment, such as 'dev', 'uat', or 'prd'."
}
variable "region" {
  type        = string
  description = "The AWS region where resources will be deployed, such as 'ap-south-1'."
}
variable "availability_zone_a" {
  type        = string
  description = "The first availability zone for deploying resources, such as 'ap-south-1a'."
}
variable "availability_zone_b" {
  type        = string
  description = "The second availability zone for deploying resources, such as 'ap-south-1b'."
}

# traffic zone variables declaration 
variable "traffic_zone_vpc_cidr_block" {
  type        = string
  description = "The CIDR block for the VPC designated for traffic zone, defining the IP address range."
}
variable "traffic_zone_vpc_public_subnet_a" {
  type        = string
  description = "The CIDR block for the avaialbility zone a public subnet in the traffic zone VPC."
}
variable "traffic_zone_vpc_public_subnet_b" {
  type        = string
  description = "The CIDR block for the avaialbility zone b public subnet in the traffic zone VPC."
}

# application zone variables declaration 
variable "application_zone_vpc_cidr_block" {
  type        = string
  description = "The CIDR block for the VPC designated for application zone, defining the IP address range."
}
variable "application_zone_vpc_public_subnet_a" {
  type        = string
  description = "The CIDR block for availability zone a public subnet in application zone vpc."
}
variable "application_zone_vpc_public_subnet_b" {
  type        = string
  description = "The CIDR block for availability zone b public subnet in application zone vpc."
}
variable "application_zone_vpc_private_subnet_a" {
  type        = string
  description = "The CIDR block for availability zone a private subnet in application zone vpc."
}
variable "application_zone_vpc_private_subnet_b" {
  type        = string
  description = "The CIDR block for availability zone b private subnet in application zone vpc."
}

# identity zone variables declaration 
variable "identity_zone_vpc_cidr_block" {
  type        = string
  description = "The CIDR block for the VPC designated for identity zone, defining the IP address range."
}
variable "identity_zone_vpc_private_subnet_a" {
  type        = string
  description = "The CIDR block for availability zone a private subnet in identity zone vpc."
}
variable "identity_zone_vpc_private_subnet_b" {
  type        = string
  description = "The CIDR block for availability zone b private subnet in identity zone vpc."
}

# management zone variable declaration 
variable "management_zone_vpc_cidr_block" {
  type        = string
  description = "The CIDR block for the VPC designated for management zone, defining the IP address range."
}
variable "management_zone_vpc_public_subnet_a" {
  type        = string
  description = "The CIDR block for availability zone a public subnet in management zone vpc."
}
variable "management_zone_vpc_public_subnet_b" {
  type        = string
  description = "The CIDR block for availability zone b public subnet in management zone vpc."
}
variable "management_zone_vpc_private_subnet_a" {
  type        = string
  description = "The CIDR block for availability zone a private subnet in management zone vpc."
}
variable "management_zone_vpc_private_subnet_b" {
  type        = string
  description = "The CIDR block for availability zone b private subnet in management zone vpc."
}


# common zone variable declaration
variable "domain_name" {
  type        = string
  description = "The domain name to be used for the application configuration."
}
variable "clientview_domain_name" {
  type        = string
  description = "Domain name for the client view application."
}
variable "bill_domain_name" {
  type        = string
  description = "Domain name for the billing application."
}
variable "primary_erp_domain_name" {
  type        = string
  description = "Primary domain name for the ERP application."
}
variable "secondary_erp_domain_name" {
  type        = string
  description = "Secondary domain name for the ERP application."
}
variable "prometheus_domain_name" {
  type        = string
  description = "Domain name for the Prometheus monitoring system."
}
variable "metrics_domain_name" {
  type        = string
  description = "Domain name for metrics monitoring."
}
variable "alerts_domain_name" {
  type        = string
  description = "Domain name for alerts monitoring."
}
variable "events_domain_name" {
  type        = string
  description = "Domain name for event tracking."
}
variable "logs_domain_name" {
  type        = string
  description = "Domain name for log management."
}
variable "users_keycloak_domain_name" {
  type        = string
  description = "Domain name for Keycloak user authentication."
}
variable "admin_keycloak_domain_name" {
  type        = string
  description = "Domain name for Keycloak admin authentication."
}
variable "error_domain_name" {
  type        = string
  description = "Domain name used for redirect to unknown request."
}
variable "aws_acm_id" {
  type        = string
  description = "The ID of the AWS ACM certificate to be used for securing communications with applications. This certificate should be associated with the domain used for all application authentication, ensuring secure HTTPS connections."
}