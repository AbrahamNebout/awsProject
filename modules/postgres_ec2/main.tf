locals {
  secret_name = "${var.name}/postgres"
}

# Dernière image Amazon Linux 2023, fournie par AWS
data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ---------- Coffre-fort du mot de passe (le contenu est écrit par la machine) ----------
resource "aws_secretsmanager_secret" "postgres" {
  name                    = local.secret_name
  description             = "Identifiants du Postgres source (dev)"
  recovery_window_in_days = 0 # dev : suppression immédiate, permet de recréer le même nom
  tags                    = var.tags
}

# ---------- Security group : aucune entrée, sortie HTTPS seulement ----------
resource "aws_security_group" "this" {
  name        = "${var.name}-postgres-ec2"
  description = "Postgres EC2 - aucune entree, sortie HTTPS"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.name}-postgres-ec2" })
}

resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.this.id
  description       = "HTTPS sortant (SSM, Docker Hub, mises a jour)"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

# ---------- Rôle IAM de la machine ----------
data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.name}-postgres-ec2"
  assume_role_policy = data.aws_iam_policy_document.assume.json
  tags               = var.tags
}

# Permet à Session Manager de fonctionner
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Droit d'écrire UNIQUEMENT ce secret-là
data "aws_iam_policy_document" "secret_write" {
  statement {
    actions   = ["secretsmanager:PutSecretValue"]
    resources = [aws_secretsmanager_secret.postgres.arn]
  }
}

resource "aws_iam_role_policy" "secret_write" {
  name   = "write-postgres-secret"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.secret_write.json
}

resource "aws_iam_instance_profile" "this" {
  name = "${var.name}-postgres-ec2"
  role = aws_iam_role.this.name
}

# ---------- La machine ----------
resource "aws_instance" "this" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  iam_instance_profile        = aws_iam_instance_profile.this.name
  associate_public_ip_address = true # nécessaire pour sortir sur Internet (pas de NAT)

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    region      = var.region
    secret_name = local.secret_name
  })
  user_data_replace_on_change = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 obligatoire
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.volume_size
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(var.tags, { Name = "${var.name}-postgres" })

  depends_on = [
    aws_iam_role_policy_attachment.ssm,
    aws_iam_role_policy.secret_write,
  ]

  lifecycle {
    ignore_changes = [ami] # évite de recréer la machine à chaque nouvelle image AWS
  }
}