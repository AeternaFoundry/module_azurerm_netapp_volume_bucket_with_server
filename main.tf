resource "azurerm_netapp_volume_bucket_with_server" "netapp_volume_bucket_with_servers" {
  for_each = var.netapp_volume_bucket_with_servers

  name                      = each.value.name
  volume_id                 = each.value.volume_id
  file_system_cifs_username = each.value.file_system_cifs_username
  path                      = each.value.path
  permissions               = each.value.permissions

  server {
    certificate_pem                = each.value.server.certificate_pem
    fqdn                           = each.value.server.fqdn
    on_certificate_conflict_action = each.value.server.on_certificate_conflict_action
  }

  dynamic "file_system_nfs_user" {
    for_each = each.value.file_system_nfs_user != null ? [each.value.file_system_nfs_user] : []
    content {
      group_id = file_system_nfs_user.value.group_id
      user_id  = file_system_nfs_user.value.user_id
    }
  }

  dynamic "key_vault" {
    for_each = each.value.key_vault != null ? [each.value.key_vault] : []
    content {
      certificate_key_vault_uri = key_vault.value.certificate_key_vault_uri
      certificate_name          = key_vault.value.certificate_name
      credentials_key_vault_uri = key_vault.value.credentials_key_vault_uri
      credentials_secret_name   = key_vault.value.credentials_secret_name
    }
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

