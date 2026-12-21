output "aws_instance_id" {
  value = aws_instance.n8n_server.id
}

output "public_dns" {
  value = aws_instance.n8n_server.public_dns
}

output "public_ip" {
  value = aws_instance.n8n_server.public_ip
}

# output "iam_role_arn" {
#   description = "IAM role ARN for GitHub Actions OIDC"
#   value = aws_iam_role.github_actions_ec2_discovery.arn
# }

output "ec2_security_group_id" {
  description = "security gorup id for the n8n ec2 instance"
  value = aws_security_group.n8n_sg.id
}