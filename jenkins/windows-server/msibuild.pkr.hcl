variable "msibuild_authorized_keys_secret" {
  description = "Secrets Manager secret holding C:/ProgramData/ssh/administrators_authorized_keys"
  type        = string
  default     = "openvpn-buildbot/msibuild/administrators_authorized_keys"
}

variable "msibuild_gcloud_config_secret" {
  description = "Secrets Manager secret holding clientLibraryConfig.json (gcloud workload identity config)"
  type        = string
  default     = "openvpn-buildbot/msibuild/clientLibraryConfig.json"
}

# secret_string, not value: for a JSON secret value returns only its first key
data "amazon-secretsmanager" "msibuild_authorized_keys" {
  name   = var.msibuild_authorized_keys_secret
  region = var.windows_server_ec2_region
}

data "amazon-secretsmanager" "msibuild_gcloud_config" {
  name   = var.msibuild_gcloud_config_secret
  region = var.windows_server_ec2_region
}

build {
  source "amazon-ebs.windows-server-2022" {
    name     = "msibuild-windows-server-2022-2.6"
    ami_name = "msibuild-windows-server-2022-2.6-8"
  }

  provisioner "file" {
    sources     = ["../../scripts/"]
    destination = "C:/Windows/Temp/scripts/"
  }
  provisioner "file" {
    sources     = ["build/"]
    destination = "C:/config"
  }
  provisioner "file" {
    content     = data.amazon-secretsmanager.msibuild_authorized_keys.secret_string
    destination = "C:/config/administrators_authorized_keys"
  }
  provisioner "file" {
    content     = data.amazon-secretsmanager.msibuild_gcloud_config.secret_string
    destination = "C:/config/clientLibraryConfig.json"
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/base.ps1"]
  }
  provisioner "powershell" {
    elevated_password = var.windows_server_winrm_password
    elevated_user     = local.user_name
    inline            = ["C:/Windows/Temp/scripts/openssh.ps1 -configfiles C:\\config"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/git.ps1"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/cmake.ps1"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/msibuilder.ps1"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/python.ps1"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/pip.ps1"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/pwsh.ps1"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/vsbuildtools.ps1"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/build-deps-unified.ps1 -configfiles C:\\config -workdir C:\\buildbot\\msbuild -debug"]
  }
  provisioner "powershell" {
    inline = ["C:/Windows/Temp/scripts/jsign.ps1 -configfiles C:\\config -workdir C:\\buildbot\\msbuild"]
  }
}
