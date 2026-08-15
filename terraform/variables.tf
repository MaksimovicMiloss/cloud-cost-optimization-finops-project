variable "aws_region" {
  description = "AWS region u kojoj se provizionira infrastruktura"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Naziv projekta, koristi se kao prefiks za sve resurse"
  type        = string
  default     = "finops-demo"
}

variable "environment" {
  description = "Naziv okruženja (dev/staging/prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR blok za VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_count" {
  description = "Broj javnih podmreža koje treba kreirati"
  type        = number
  default     = 2
}

variable "admin_cidr" {
  description = "CIDR blok kojem je dozvoljen SSH pristup web instancama (u realnom projektu ograničiti na svoj IP)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "web_instance_count" {
  description = "Broj web (aplikativnih) EC2 instanci"
  type        = number
  default     = 2
}

variable "web_instance_type" {
  description = "Tip EC2 instance za web servere"
  type        = string
  default     = "t3.medium"
}

variable "web_ami" {
  description = "AMI ID za web instance (ilustrativna vrednost - Ubuntu 22.04 LTS, eu-central-1). Ako radiš stvaran apply, proveri važeći AMI za svoj region."
  type        = string
  default     = "ami-0084a47cc718c111a"
}

variable "web_root_volume_gb" {
  description = "Veličina root diska (GB) za web instance"
  type        = number
  default     = 30
}

variable "db_engine_version" {
  description = "Verzija PostgreSQL engine-a za RDS"
  type        = string
  default     = "16.4"
}

variable "db_instance_class" {
  description = "Instance klasa za RDS bazu"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage_gb" {
  description = "Veličina diska (GB) dodeljena RDS instanci"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Naziv inicijalne baze podataka"
  type        = string
  default     = "finopsdemo"
}

variable "db_username" {
  description = "Korisničko ime za bazu podataka"
  type        = string
  default     = "finopsadmin"
}

variable "db_password" {
  description = "Lozinka za bazu podataka. OBAVEZNO override-uj preko terraform.tfvars (koji NIJE u git-u) ili env promenljive TF_VAR_db_password - nikad je ne ostavljaj hardkodovanu."
  type        = string
  default     = "ChangeMe123!"
  sensitive   = true
}

variable "db_multi_az" {
  description = "Da li RDS instanca treba da bude Multi-AZ (značajno utiče na cenu - dobar primer za Infracost diff)"
  type        = bool
  default     = false
}
