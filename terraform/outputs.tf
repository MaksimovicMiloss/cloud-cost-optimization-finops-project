output "vpc_id" {
  description = "ID kreiranog VPC-a"
  value       = aws_vpc.main.id
}

output "web_public_ips" {
  description = "Javne IP adrese web instanci"
  value       = aws_instance.web[*].public_ip
}

output "s3_bucket_name" {
  description = "Naziv S3 bucket-a za assets"
  value       = aws_s3_bucket.assets.bucket
}

output "db_endpoint" {
  description = "Endpoint RDS baze podataka"
  value       = aws_db_instance.main.endpoint
  sensitive   = true
}
