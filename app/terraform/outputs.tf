output "public_ip" { value = aws_instance.web.public_ip }
output "app_url" { value = "http://${aws_instance.web.public_ip}" }
output "instance_id" { value = aws_instance.web.id }
output "ecr_repository_url" { value = aws_ecr_repository.app.repository_url }
output "deploy_role_arn" { value = aws_iam_role.deploy.arn }
output "backup_bucket" { value = aws_s3_bucket.backup.bucket }
