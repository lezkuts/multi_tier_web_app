output "alb_dns_name" {

    description = "The DNS name of the Application Load Balancer."
    value = aws_lb.app.dns_name

}

output "rds_endpoint" {
    description = "The endpoint of the RDS instance."
    value = aws_db_instance.main.endpoint
}

output "vpc_id" {
    description = "The ID of the VPC."
    value = aws_vpc.main.id
}

output "main_subnet_id" {
    description = "The ID of the first public subnet."
    value = aws_subnet.main.id
}

output "public_subnet_1_id" {
    description = "The ID of the second public subnet."
    value = aws_subnet.public_subnet_1.id
}

output "private_app_subnet_1_id" {
    description = "The ID of the first private application subnet."
    value = aws_subnet.private_app_subnet_1.id
}

output "private_app_subnet_2_id" {
    description = "The ID of the second private application subnet."
    value = aws_subnet.private_app_subnet_2.id
}

output "private_db_subnet_1_id" {
    description = "The ID of the first private database subnet."
    value = aws_subnet.private_db_subnet_1.id
}
