resource "aws_key_pair" "app_key" {
    key_name   = "app-key"
    public_key = file(pathexpand("~/.ssh/multi-tier-app.pub")) 
}
resource "aws_launch_template" "multi_tier_app" {
    name = "multi_tier_app"
    image_id = "ami-0dba2cb6798deb6d8"
    instance_type = "t3.micro"
    key_name = aws_key_pair.app_key.key_name

    network_interfaces {
        associate_public_ip_address = false
        security_groups = [aws_security_group.ec2_sg.id]
    }

    iam_instance_profile {
        name = aws_iam_instance_profile.ec2_profile.name
    }

    user_data = base64encode(<<-EOF
                #!/bin/bash
                apt update -y
                apt install -y apache2
                systemctl start apache2
                systemctl enable apache2
                echo "Hello, World!" > /var/www/html/index.html
                EOF
            )
}
resource "aws_lb" "app" {
    name = "app-alb"
    internal = false
    load_balancer_type = "application"
    security_groups = [aws_security_group.alb_sg.id]
    subnets = [aws_subnet.main.id, aws_subnet.public_subnet_1.id]

    tags = {
        Name = "app-alb"
    }
}
resource "aws_lb_target_group" "app_tg" {
    name = "app-tg"
    port = 80
    protocol = "HTTP"
    vpc_id = aws_vpc.main.id

    health_check {
        path = "/"
        interval = 30
        timeout = 5
        healthy_threshold = 2
        unhealthy_threshold = 2
        matcher = "200-299"
    }

    tags = {
        Name = "app-tg"
    }
  
}

resource "aws_lb_listener" "http" {
    load_balancer_arn = aws_lb.app.arn
    port = 80
    protocol = "HTTP"

    default_action {
        type = "forward"
        target_group_arn = aws_lb_target_group.app_tg.arn
    }
}

resource "aws_autoscaling_group" "app_asg" {
    name = "app-asg"
    max_size = 3
    min_size = 1
    desired_capacity = 2
    target_group_arns = [aws_lb_target_group.app_tg.arn]

    launch_template {
        id = aws_launch_template.multi_tier_app.id
        version = "$Latest"
        
    }
    
    vpc_zone_identifier = [aws_subnet.private_app_subnet_1.id, aws_subnet.private_app_subnet_2.id]

    tag {
        key = "Name"
        value = "app-instance"
        propagate_at_launch = true
    }
}
resource "aws_iam_role" "ec2_role" {
  name = "ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2-ssm-profile"
  role = aws_iam_role.ec2_role.name
}

