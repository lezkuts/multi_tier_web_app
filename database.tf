
resource "aws_db_subnet_group" "main" {
    name = "main-db-subnet-group"
    subnet_ids = [aws_subnet.private_db_subnet_1.id, aws_subnet.private_db_subnet_2.id]

    tags = {
        Name = "main-db-subnet-group"
    }
}

resource "aws_db_instance" "main" {
    identifier = "main-db-instance"
    allocated_storage = 20
    engine = "mysql"
    engine_version = "8.0"
    instance_class = "db.t3.micro"

    db_name = "mydb"
    username = "admin"
    password = "password123"

    db_subnet_group_name = aws_db_subnet_group.main.name
    vpc_security_group_ids = [aws_security_group.rds_sg.id]

    skip_final_snapshot = true

    tags = {
        Name = "main-db-instance"
    }
}