resource "aws_db_instance" "main" {
  identifier     = "portfolio-mysql-db"
  engine         = "mysql"
  instance_class = "db.t3.micro"

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name                     = "portfolio"
  username                    = "dbadmin"
  manage_master_user_password = true
  port                        = 3306

  db_subnet_group_name = aws_db_subnet_group.database.name

  vpc_security_group_ids = [
    aws_security_group.database.id
  ]

  publicly_accessible = false
  multi_az            = true

  backup_retention_period    = 7
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "portfolio-mysql-final"

  tags = {
    Name        = "portfolio-mysql-db"
    Project     = "aws-hands-on-labs"
    Environment = "lab"
    ManagedBy   = "Terraform"
  }
}
