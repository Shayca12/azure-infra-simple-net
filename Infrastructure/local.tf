locals {
  name_prefix = "${var.workload}-${var.env}-${var.region}-${var.instance}"
}

resource "random_string" "sa" {
  length  = 6
  special = false
  upper   = false
}

locals {
  storage_account_name = "simpnet${random_string.sa.result}"
}
