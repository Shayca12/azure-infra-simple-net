locals {
  db_cloud_init = <<-CLOUDINIT
  #cloud-config
  package_update: true
  packages:
    - nfs-common
    - postgresql
    - postgresql-contrib

  runcmd:
    # 1) Create mount directory
    - mkdir -p ${var.mount_path}

    # 2) Mount Azure Files NFS (classic Microsoft.Storage format)
    #    <StorageAccount>.file.core.windows.net:/<StorageAccount>/<ShareName>
    - bash -lc "mount -t nfs ${var.storage_account_name}.file.core.windows.net:/${var.storage_account_name}/${var.storage_share_name} ${var.mount_path} -o vers=4,minorversion=1,sec=sys,nconnect=4"

    # 3) Persist mount in /etc/fstab
    - bash -lc "grep -q '${var.storage_account_name}.file.core.windows.net:/${var.storage_account_name}/${var.storage_share_name}' /etc/fstab || echo '${var.storage_account_name}.file.core.windows.net:/${var.storage_account_name}/${var.storage_account_name}/${var.storage_share_name} ${var.mount_path} nfs vers=4,minorversion=1,_netdev,nofail,sec=sys,nconnect=4 0 0' >> /etc/fstab"
    # NOTE: We'll rewrite fstab line correctly right after (avoid duplicate mistakes)
    - bash -lc "sed -i 's#${var.storage_account_name}/${var.storage_account_name}/${var.storage_share_name}#${var.storage_account_name}/${var.storage_share_name}#g' /etc/fstab"

    # 4) Prepare PostgreSQL data dir on the mounted share
    - mkdir -p ${var.mount_path}/postgresql
    - chown -R postgres:postgres ${var.mount_path}/postgresql
    - chmod 700 ${var.mount_path}/postgresql

    # 5) Move existing PGDATA to mounted path (version-aware)
    - bash -lc "set -e; systemctl stop postgresql; ver=$(psql -V | awk '{print $3}' | cut -d. -f1); PGDATA=/var/lib/postgresql/${ver}/main; CONF=/etc/postgresql/${ver}/main/postgresql.conf; HBA=/etc/postgresql/${ver}/main/pg_hba.conf; if [ -d \"$PGDATA\" ]; then rsync -a \"$PGDATA/\" '${var.mount_path}/postgresql/'; chown -R postgres:postgres '${var.mount_path}/postgresql'; sed -i \"s#^data_directory\\s*=.*#data_directory = '${var.mount_path}/postgresql'#\" \"$CONF\" || echo \"data_directory = '${var.mount_path}/postgresql'\" >> \"$CONF\"; fi; echo \"listen_addresses = '*'\" >> \"$CONF\"; echo \"host all all ${var.app_subnet_cidr} md5\" >> \"$HBA\"; systemctl start postgresql"

  CLOUDINIT
}