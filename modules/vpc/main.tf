resource "aws_vpc" "my_vpc" {
    cidr_block = "10.0.0.0/16" 
    enable_dns_hostnames = "true"
    enable_dns_support = "true"

    tags = {
        name = "${var.cluster_name}-vpc"
        "kubernetes.io/cluster/${var.cluster_name}" = "shared"
    }
}

resource "aws_subnet" "private" {
    count = length(var.private_subnet_cidrs)
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = var.private_subnet_cidrs[count.index]
    availability_zone = var.availability_zones[count.index]

    tags = {
      name = "${var.cluster_name}-private-subnet-${count.index + 1}"
        "kubernetes.io/cluster/${var.cluster_name}" = "shared"
        "kubernetes.io/role/internal-elb" = "1"
    }
}

resource "aws_subnet" "public" {
    count = length(var.public_subnet_cidrs)
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = var.public_subnet_cidrs[count.index]
    availability_zone = var.availability_zones[count.index]
    map_public_ip_on_launch = true

    tags = {
      name = "${var.cluster_name}-public-subnet-${count.index + 1}"
        "kubernetes.io/cluster/${var.cluster_name}" = "shared"
        "kubernetes.io/role/elb" = "1"
    }
}

resource "aws_internet_gateway" "my_igw" {
    vpc_id = aws_vpc.my_vpc.id

    tags = {
      name = "${var.cluster_name}-igw"
    }
}

resource "aws_eip" "my_eip" {
    count = length(var.public_subnet_cidrs)
  domain = aws_vpc.my_vpc.id

  tags = {
    name = "${var.cluster_name}-nat-eip-${count.index + 1}"
  }
}

resource "aws_nat_gateway" "my_nat" {
    count = length(var.public_subnet_cidrs)
  allocation_id = aws_eip.my_eip.id
  subnet_id = aws_subnet.public.id  

  tags = {
    name = "${var.cluster_name}-nat-gateway-${count.index + 1}"
  }
}

resource "aws_route_table" "public" { 
    vpc_id = aws_vpc.my_vpc.id 
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.my_igw.id

        }
        tags = {
            name = "${var.cluster_name}-public-route-table"
    }
}

resource "aws_route_table" "private" { 
vpc_id = aws_vpc.my_vpc.id 
route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.my_nat.id
    }
    tags = {
        name = "${var.cluster_name}-private-route-table"
    }
}
resource "aws_route_table_association" "public" {
    count = length(var.public_subnet_cidrs)
    subnet_id = aws_subnet.public[count.index].id
    route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
    count = length(var.private_subnet_cidrs)
    subnet_id = aws_subnet.private[count.index].id
    route_table_id = aws_route_table.private.id
}   