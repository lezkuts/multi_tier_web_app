resource "aws_vpc" "main" {
    cidr_block = var.vpc_cidr

    tags = {
        Name = "${var.project_name}-vpc"
        Environment = var.environment
    }
  
}
resource "aws_subnet" "main" {
    vpc_id = aws_vpc.main.id
    cidr_block = var.public_subnet_1_cidr

    tags = {
        Name = "${var.project_name}-main-subnet"
        Environment = var.environment
    }

    availability_zone = var.az_1

}
resource "aws_subnet" "public_subnet_1" {
    vpc_id = aws_vpc.main.id
    cidr_block = var.public_subnet_2_cidr

    tags = {
        Name = "${var.project_name}-public-subnet-1"
        Environment = var.environment
    }

    availability_zone = var.az_2

}

resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.main.id

    tags = {
        Name = "${var.project_name}-igw"
        Environment = var.environment
    }
}
resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet_1.id

  tags = {
    Name = "${var.project_name}-nat-gateway"
    Environment = var.environment
  }
}
resource "aws_route_table" "main" {
    vpc_id = aws_vpc.main.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }

    tags = {
        Name = "${var.project_name}-main-route-table"
        Environment = var.environment
    }
}

resource "aws_route_table_association" "main" {
    subnet_id = aws_subnet.main.id
    route_table_id = aws_route_table.main.id
}


resource "aws_route_table_association" "public_subnet_1" {
        subnet_id = aws_subnet.public_subnet_1.id
        route_table_id = aws_route_table.main.id
}

resource "aws_subnet" "private_app_subnet_1" {
    vpc_id = aws_vpc.main.id
    cidr_block = var.private_app_subnet_1_cidr

    tags = {
        Name = "${var.project_name}-private-app-subnet-1"
        Environment = var.environment
    }

    availability_zone = var.az_1
}

resource "aws_subnet" "private_app_subnet_2" {
    vpc_id = aws_vpc.main.id
    cidr_block = var.private_app_subnet_2_cidr

    tags = {
        Name = "${var.project_name}-private-app-subnet-2"
        Environment = var.environment
    }

    availability_zone = var.az_2
}

resource "aws_subnet" "private_db_subnet_1" {
    vpc_id = aws_vpc.main.id
    cidr_block = var.private_db_subnet_1_cidr

    tags = {
        Name = "${var.project_name}-private-db-subnet-1"
        Environment = var.environment
    }

    availability_zone = var.az_1
}

resource "aws_subnet" "private_db_subnet_2" {
    vpc_id = aws_vpc.main.id
    cidr_block = var.private_db_subnet_2_cidr

    tags = {
        Name = "${var.project_name}-private-db-subnet-2"
        Environment = var.environment
    }

    availability_zone = var.az_2
}


resource "aws_route_table" "private_route_table" {
    vpc_id = aws_vpc.main.id

    route {
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.nat_gw.id
    }

    tags = {
        Name = "${var.project_name}-private-route-table"
        Environment = var.environment
    }
}

resource "aws_route_table_association" "private_app_subnet_1" {
    subnet_id = aws_subnet.private_app_subnet_1.id
    route_table_id = aws_route_table.private_route_table.id
}

resource "aws_route_table_association" "private_app_subnet_2" {
    subnet_id = aws_subnet.private_app_subnet_2.id
    route_table_id = aws_route_table.private_route_table.id
}
