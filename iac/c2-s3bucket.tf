resource "random_string" "suffix"{
    length =6
    special = false
    upper = false
}
resource "aws_s3_bucket" "demo_bucket"{
  bucket = "devopsricha-${random_string.suffix.id}"
  tags = {
    Name = "DevOps demo"
    Environment = "Dev"
  }
}