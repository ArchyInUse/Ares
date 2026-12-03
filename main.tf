module "network" {
  source = "./modules/networking"

  vpc_cidr    = var.vpc_cidr
  project     = var.project
  subnet_azs  = var.subnet_azs
  environment = var.environment
  enable_nat  = var.enable_nat
}

module "security_groups" {
  source      = "./modules/security"
  vpc_id      = module.network.vpc_id
  environment = var.environment
  project     = var.project
}

module "compute" {
  source          = "./modules/compute"
  ec2_sg_id       = module.security_groups.ec2_sg_id
  private_subnets = module.network.private_subnets
  instance_type   = var.instance_type
  environment     = var.environment
  project         = var.project
}

module "alb" {
  source            = "./modules/alb"
  project           = var.project
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security_groups.alb_sg_id
  environment       = var.environment
  instance_ids      = module.compute.instance_ids
  vpc_id            = module.network.vpc_id
}