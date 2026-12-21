output "tfstate_bucket_arn" {
  description = "ARN of the terraform remote state s3 bucket"
  value = aws_s3_bucket.tfstate_bucket.arn
}

output "tfstate_bucket_id" {
    description = "Bucket ID (SAME AS NAME) for terraform state"
    value = aws_s3_bucket.tfstate_bucket.id
}

output "vpc_id" {
  value = aws_vpc.main.id
  description = "The ID of the created VPC"
}

output "public_subnet_ids"{
  value = [for s in aws_subnet.public: s.id]
  description = "List of public subnet IDs"
}

output "private_subnets_ids" {
  value = [for s in aws_subnet.private: s.id]
  description = "List of private subnet IDs"
}

output "public_subnet_map" {
  value = { for az, subnet in aws_subnet.public: az => subnet.id }
  description = "Map of AZ to public subnet ID"
  
}