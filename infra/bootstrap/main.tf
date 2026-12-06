# Bootstrap: crea el bucket de S3 donde Terraform guardará su estado (ver ADR 0001).

# Un "data source" no crea nada: lee información que ya existe.
# Acá pedimos a AWS el ID de la cuenta con la que estamos conectados.
data "aws_caller_identity" "current" {}

locals {
  # Los nombres de bucket son únicos en todo AWS. Agregar el ID de la cuenta lo
  # hace único sin tener que escribir ese número en el repo (que es público).
  bucket_name = "${var.project}-tfstate-${data.aws_caller_identity.current.account_id}"
}

# 1) El bucket.
resource "aws_s3_bucket" "tfstate" {
  bucket = local.bucket_name

  # Protección: si alguien intenta destruirlo, Terraform se niega.
  # Perder este bucket es perder el mapa de todo lo que Terraform administra.
  lifecycle {
    prevent_destroy = true
  }
}

# 2) Versionado: guarda las versiones anteriores del estado, para poder volver atrás.
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

# 3) Cifrado en reposo con claves que administra S3 (AES256). No tiene costo extra.
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4) Bloqueo de acceso público: aunque alguien se equivoque con un permiso, el bucket no se expone.
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 5) Política del bucket: rechaza cualquier pedido que no use HTTPS.
data "aws_iam_policy_document" "tls_only" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.tfstate.arn,
      "${aws_s3_bucket.tfstate.arn}/*",
    ]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  policy = data.aws_iam_policy_document.tls_only.json

  # Primero el bloqueo de acceso público, después la política: evita un error de orden.
  depends_on = [aws_s3_bucket_public_access_block.tfstate]
}

# 6) Limpieza: las versiones viejas del estado se borran a los 90 días, para no acumular costo.
resource "aws_s3_bucket_lifecycle_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    id     = "expirar-versiones-viejas"
    status = "Enabled"

    filter {} # sin filtro: aplica a todo el bucket

    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  # El versionado tiene que existir antes de configurar el ciclo de vida.
  depends_on = [aws_s3_bucket_versioning.tfstate]
}
