output "vpc_id" {
  value = module.web_stack.vpc_id
}

output "web_instance_id" {
  value = module.web_stack.web_instance_id
}

output "web_public_ip" {
  value = module.web_stack.web_public_ip
}

output "web_url" {
  value = module.web_stack.web_url
}

output "cloudwatch_alarm_name" {
  value = module.web_stack.cloudwatch_alarm_name
}

output "app_config_value_length" {
  value = module.web_stack.app_config_value_length
  sensitive = true
}
