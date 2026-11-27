module "web_stack" {
  source = "../modules/web_stack"

  environment               = var.environment
  owner                     = var.owner
  vpc_cidr                  = var.vpc_cidr
  instance_type             = var.instance_type
  app_config_parameter_name = var.app_config_parameter_name
}
