# Permite que GitHub Actions asuma roles de AWS sin access keys (ver ADR 0007).

data "aws_caller_identity" "current" {}

locals {
  # Mismo nombre que calcula el módulo bootstrap.
  state_bucket_arn = "arn:aws:s3:::${var.project}-tfstate-${data.aws_caller_identity.current.account_id}"

  # Cómo se identifica este repo en el claim "sub" del token. GitHub incluye los IDs numéricos
  # (inmutables) junto a los nombres: repo:<dueño>@<id>/<repo>@<id>:<contexto>.
  # Así, si alguien recrea el repo con el mismo nombre, el ID cambia y el token deja de servir.
  owner_name = split("/", var.github_repo)[0]
  repo_name  = split("/", var.github_repo)[1]
  sub_prefix = "repo:${local.owner_name}@${var.github_owner_id}/${local.repo_name}@${var.github_repo_id}"
}

# 1) Proveedor de identidad: le dice a IAM "confiá en los tokens que firma GitHub Actions".
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"] # el "audience" que tiene que traer el token
}

# 2) Trust policy del rol de PLAN: solo tokens de PRs de este repo.
# "sub" es quién dice ser el token; "aud" es para quién fue emitido.
data "aws_iam_policy_document" "trust_plan" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${local.sub_prefix}:pull_request"]
    }
  }
}

# 3) Trust policy del rol de APPLY: solo jobs que corren en el environment de GitHub
# (el environment es donde Fran tiene que aprobar a mano antes de que el job arranque).
data "aws_iam_policy_document" "trust_apply" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${local.sub_prefix}:environment:${var.environment}"]
    }
  }
}

# 4) Rol de plan: solo lectura de la cuenta + acceso mínimo al bucket del estado.
resource "aws_iam_role" "plan" {
  name               = "${var.project}-${var.environment}-terraform-plan"
  assume_role_policy = data.aws_iam_policy_document.trust_plan.json
}

resource "aws_iam_role_policy_attachment" "plan_readonly" {
  role       = aws_iam_role.plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Terraform necesita leer el estado y crear/borrar el archivo de bloqueo (*.tflock) al hacer plan.
# No puede escribir el estado en sí.
data "aws_iam_policy_document" "plan_state" {
  statement {
    sid       = "ListarBucket"
    actions   = ["s3:ListBucket"]
    resources = [local.state_bucket_arn]
  }

  statement {
    sid       = "LeerEstado"
    actions   = ["s3:GetObject"]
    resources = ["${local.state_bucket_arn}/*"]
  }

  statement {
    sid       = "BloquearEstado"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${local.state_bucket_arn}/*.tflock"]
  }
}

resource "aws_iam_role_policy" "plan_state" {
  name   = "estado-terraform"
  role   = aws_iam_role.plan.id
  policy = data.aws_iam_policy_document.plan_state.json
}

# 5) Rol de apply: permisos amplios, protegidos por el environment con aprobación.
# AdministratorAccess es un punto de partida (ADR 0007): se achica cuando se sepa qué usa cada módulo.
resource "aws_iam_role" "apply" {
  name               = "${var.project}-${var.environment}-terraform-apply"
  assume_role_policy = data.aws_iam_policy_document.trust_apply.json
}

resource "aws_iam_role_policy_attachment" "apply_admin" {
  role       = aws_iam_role.apply.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
