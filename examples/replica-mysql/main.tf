locals {
  name        = "clouddrove"
  environment = "test"
  region      = "eu-west-1"
  label_order = ["name", "environment"]
}

provider "aws" {
<<<<<<< HEAD
  region = "ca-central-1"
=======
  region = local.region
>>>>>>> upstream/master
}

module "vpc" {
  source  = "clouddrove/vpc/aws"
  version = "2.0.5"

  name        = "${local.name}-vpc"
  environment = local.environment
  label_order = local.label_order

  cidr_block = "10.0.0.0/16"
}

module "subnets" {
  source  = "clouddrove/subnet/aws"
  version = "2.0.3"

  name        = "${local.name}-subnets"
  environment = local.environment
  label_order = local.label_order

<<<<<<< HEAD
  availability_zones = ["ca-central-1a", "ca-central-1b", "ca-central-1c"]
=======
  availability_zones = ["${local.region}a", "${local.region}b", "${local.region}c"]
>>>>>>> upstream/master
  vpc_id             = module.vpc.vpc_id
  type               = "public"
  igw_id             = module.vpc.igw_id
  cidr_block         = module.vpc.vpc_cidr_block
  ipv6_cidr_block    = module.vpc.ipv6_cidr_block
}

module "mysql" {
  source = "../../"

  name                 = "${local.name}-rds"
  environment          = local.environment
  label_order          = local.label_order
  enabled              = true
  engine               = "mysql"
  engine_version       = "8.4"
  instance_class       = "db.t4g.large"
  allocated_storage    = 20
  identifier           = ""
  snapshot_identifier  = ""
  kms_key_id           = ""
  enabled_read_replica = true
  storage_type         = "gp3"
  # DB Details
  db_name  = "replica"
  username = "replica_mysql"
  password = "clkjvnsdikjhdsijfsdli"

  port               = 3306
  maintenance_window = "Mon:00:00-Mon:03:00"
  backup_window      = "03:00-06:00"
  multi_az           = true

  ####----------------------------------------------------------------------------------
  ## Below A security group controls the traffic that is allowed to reach and leave the resources that it is associated with.
  ####----------------------------------------------------------------------------------
  vpc_id        = module.vpc.vpc_id
  allowed_ip    = [module.vpc.vpc_cidr_block]
  allowed_ports = [3306]

  # disable backups to create DB faster
  backup_retention_period = 1

  enabled_cloudwatch_logs_exports = ["general"]

  # DB subnet group
  subnet_ids          = module.subnets.public_subnet_id
  publicly_accessible = false

  # DB parameter group
  enabled_parameter_group = true
  family                  = "mysql8.0"

  # DB option group
  major_engine_version       = "8.4"
  auto_minor_version_upgrade = false
  # Snapshot name upon DB deletion

  # Database Deletion Protection
  deletion_protection = true

  ###ssm parameter
  ssm_parameter_endpoint_enabled = true
}
