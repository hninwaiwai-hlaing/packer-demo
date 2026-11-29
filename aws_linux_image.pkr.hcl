packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.8.4"
    }
  }
}

source "amazon-ebs" "amazon-linux-customer-profile" {
  ami_name      = "${var.owner}-amazon-linux-customer-profile-fake-service-{{timestamp}}"
  region        = "${var.aws_region}"
  instance_type = var.aws_instance_type
  profile       = var.aws_profile

  tags = {
    Name = "${var.owner}-amazon-linux-customer-profile-fake-service"
  }
  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "al2023-ami-*x86_64"
      root-device-type    = "ebs"
    }
    owners      = ["137112412989"]
    most_recent = true
  }
  communicator = "ssh"
  ssh_username = "ec2-user"
}
build {
  sources = [
    "source.amazon-ebs.amazon-linux-customer-profile"
  ]

  provisioner "file" {
    source      = "${path.root}/scripts/fake-service.zip"
    destination = "/home/ec2-user/fake-service.zip"
  }

  provisioner "shell" {
    script = "${path.root}/scripts/customer_profile_userdata.sh"

    execute_command = "sudo -E sh -c '{{ .Path }}'"
  }
}

source "amazon-ebs" "amazon-linux-account" {
  ami_name      = "${var.owner}-amazon-linux-account-fake-service-{{timestamp}}"
  region        = "${var.aws_region}"
  instance_type = var.aws_instance_type
  profile       = var.aws_profile

  tags = {
    Name = "${var.owner}-amazon-linux-account-fake-service"
  }
  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "al2023-ami-*x86_64"
      root-device-type    = "ebs"
    }
    owners      = ["137112412989"]
    most_recent = true
  }
  communicator = "ssh"
  ssh_username = "ec2-user"
}
build {
  sources = [
    "source.amazon-ebs.amazon-linux-account"
  ]

  provisioner "file" {
    source      = "${path.root}/scripts/fake-service.zip"
    destination = "/home/ec2-user/fake-service.zip"
  }

  provisioner "shell" {
    script = "${path.root}/scripts/account_userdata.sh"

    execute_command = "sudo -E sh -c '{{ .Path }}'"
  }
}

source "amazon-ebs" "amazon-linux-statement" {
  ami_name      = "${var.owner}-amazon-linux-statement-fake-service-{{timestamp}}"
  region        = "${var.aws_region}"
  instance_type = var.aws_instance_type
  profile       = var.aws_profile

  tags = {
    Name = "${var.owner}-amazon-linux-statement-fake-service"
  }
  source_ami_filter {
    filters = {
      virtualization-type = "hvm"
      name                = "al2023-ami-*x86_64"
      root-device-type    = "ebs"
    }
    owners      = ["137112412989"]
    most_recent = true
  }
  communicator = "ssh"
  ssh_username = "ec2-user"
}
build {
  sources = [
    "source.amazon-ebs.amazon-linux-statement"
  ]

  provisioner "file" {
    source      = "${path.root}/scripts/fake-service.zip"
    destination = "/home/ec2-user/fake-service.zip"
  }

  provisioner "shell" {
    script = "${path.root}/scripts/statement_userdata.sh"

    execute_command = "sudo -E sh -c '{{ .Path }}'"
  }
}