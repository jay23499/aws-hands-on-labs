resource "aws_iam_role" "web" {
  name = "portfolio-arr-web-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "assets" {
  name = "portfolio-arr-assets-read"
  role = aws_iam_role.web.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["s3:GetObject"]
      Resource = [
        "${aws_s3_bucket.assets.arn}/red/index.html",
        "${aws_s3_bucket.assets.arn}/blue/index.html"
      ]
    }]
  })
}

resource "aws_iam_instance_profile" "web" {
  name = "portfolio-arr-web-profile"
  role = aws_iam_role.web.name
}
