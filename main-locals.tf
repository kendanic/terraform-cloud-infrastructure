# declare the conditions based on the environments
locals {
  clientview_route53_record_name     = var.environment_name == "prd" ? var.clientview_domain_name : "${var.environment_name}-${var.clientview_domain_name}"
  bill_route53_record_name           = var.environment_name == "prd" ? var.bill_domain_name : "${var.environment_name}-${var.bill_domain_name}"
  primary_erp_route53_record_name    = var.environment_name == "prd" ? var.primary_erp_domain_name : "${var.environment_name}-${var.primary_erp_domain_name}"
  secondary_erp_route53_record_name  = var.environment_name == "prd" ? var.secondary_erp_domain_name : "${var.environment_name}-${var.secondary_erp_domain_name}"
  prometheus_route53_record_name     = var.environment_name == "prd" ? var.prometheus_domain_name : "${var.environment_name}-${var.prometheus_domain_name}"
  metrics_route53_record_name        = var.environment_name == "prd" ? var.metrics_domain_name : "${var.environment_name}-${var.metrics_domain_name}"
  events_route53_record_name         = var.environment_name == "prd" ? var.events_domain_name : "${var.environment_name}-${var.events_domain_name}"
  logs_route53_record_name           = var.environment_name == "prd" ? var.logs_domain_name : "${var.environment_name}-${var.logs_domain_name}"
  users_keycloak_route53_record_name = var.environment_name == "prd" ? var.users_keycloak_domain_name : "${var.environment_name}-${var.users_keycloak_domain_name}"
  admin_keycloak_route53_record_name = var.environment_name == "prd" ? var.admin_keycloak_domain_name : "${var.environment_name}-${var.admin_keycloak_domain_name}"
}