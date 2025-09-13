resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "postgres-db-subnet-group"
  subnet_ids = var.subnet_ids

  tags = {
    Name = "Postgres DB Subnet Group"
  }
}

resource "aws_db_instance" "postgres_db" {
  identifier           = "postgres-db"
  allocated_storage    = 20
  storage_type         = "gp2"
  engine               = "postgres"
  engine_version       = "14.6"
  instance_class       = "db.t3.micro"
  db_name              = var.db_name
  username             = var.db_user
  password             = var.db_password
  parameter_group_name = "default.postgres14"
  skip_final_snapshot  = true
  vpc_security_group_ids = [var.security_group_id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name
}

output "rds_endpoint" {
  value = aws_db_instance.postgres_db.endpoint
}