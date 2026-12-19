#resource-1: VPC
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support = true
  tags = merge(var.tags, {Name = "${var.environment_name}-vpc"})
  lifecycle {
    prevent_destroy = false
  }
}
#resource-2: Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = merge(var.tags, {Name = "${var.environment_name}-igw"})
}
#resource-3: Public Subnet
resource "aws_subnet" "public" {
  for_each = {for idx, az in local.azs: az => local.public_subnets[idx]} #each.key has a each.value,EX: us-east-1b = 10.0.0.1/24, us-east-1a = 10.0.0.0/24
  vpc_id = aws_vpc.main.id
  cidr_block = each.value
  availability_zone = each.key
  map_public_ip_on_launch = true
   tags = merge(var.tags, {Name = "${var.environment_name}-public-${each.key}"})
}
#resource-4: Private Subnet
resource "aws_subnet" "private" {
  for_each = {for idx, az in local.azs: az => local.private_subnets[idx]}
  vpc_id = aws_vpc.main.id
  cidr_block = each.value
  availability_zone = each.key
   tags = merge(var.tags, {Name = "${var.environment_name}-private-${each.key}"})
}
#resource-5: Elastic IP for NAT Gateway
resource "aws_eip" "nat" {
  tags = merge(var.tags, {Name = "${var.environment_name}-nat-eip"})
}
#resource-6: NAT Gateway
resource "aws_nat_gateway" "nat"{
  allocation_id = aws_eip.nat.id
  subnet_id = value(aws_subnet.public)[0].id
  tags = merge(var.tags, {Name = "${var.environment_name}-nat-gw"})
  depends_on = [aws_internet_gateway.igw]
}

#resource-7: Public Route Table
resource "aws_route_table" "public_RT"{
  vpc_id = aws_vpc.main.id
  tags = merge(var.tags, {Name = "${var.environment_name}-public-route-table"})
  route{
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

#resource-7: Public Route Table associate to public Subnet
resource "aws_route_table_association" "public_rt_association" {
  for_each = aws_subnet.public
  subnet_id = each.value.subnet_id
  route_table_id = aws_route_table.public_RT.id
}

#resource-8: Private Route Table
resource "aws_route_table" "private_RT" {
  vpc_id = aws_vpc.main.vpc_id
  tags = merge(var.tags, {Name = "${var.environment_name}-private-route-table"})
  route{
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
}
#resource-9: Route Table associate to private subnet
resource "aws_route_table_association" "private_rt_association" {
  for_each = aws_subnet.private
  subnet_id = each.value.subnet_id
  route_table_id = aws_route_table.private_RT
}


