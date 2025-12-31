locals {
  db_cloud_init = <<-CLOUDINIT
  #cloud-config
  package_update: true
  packages:
    - nfs-common
    - postgresql
    - postgresql-contrib
    - rsync

  runcmd:
    # 1) Mount directory
    - mkdir -p ${var.mount_path}

    # 2) Mount Azure Files NFS
    - bash -lc "mount -t nfs ${var.storage_account_name}.file.core.windows.net:/${var.storage_account_name}/${var.storage_share_name} ${var.mount_path} -o vers=4,minorversion=1,sec=sys,nconnect=4 || true"

    # 3) Persist in fstab
    - bash -lc "grep -q '${var.storage_account_name}.file.core.windows.net:/${var.storage_account_name}/${var.storage_share_name}' /etc/fstab || echo '${var.storage_account_name}.file.core.windows.net:/${var.storage_account_name}/${var.storage_share_name} ${var.mount_path} nfs vers=4,minorversion=1,_netdev,nofail,sec=sys,nconnect=4 0 0' >> /etc/fstab"

    # 4) Prepare PG dir on NFS
    - mkdir -p ${var.mount_path}/postgresql
    - chown -R postgres:postgres ${var.mount_path}/postgresql
    - chmod 700 ${var.mount_path}/postgresql

    # 5) Move PGDATA + configure Postgres + create DB/User
    - bash -lc "set -e
        systemctl stop postgresql || true

        ver=$$(psql -V | awk '{print $$3}' | cut -d. -f1)
        PGDATA=/var/lib/postgresql/$${ver}/main
        CONF=/etc/postgresql/$${ver}/main/postgresql.conf
        HBA=/etc/postgresql/$${ver}/main/pg_hba.conf

        if [ -d \"$$PGDATA\" ] && [ ! -f '${var.mount_path}/postgresql/PG_VERSION' ]; then
          rsync -a \"$$PGDATA/\" '${var.mount_path}/postgresql/'
          chown -R postgres:postgres '${var.mount_path}/postgresql'
        fi

        grep -q \"^data_directory\" \"$$CONF\" && sed -i \"s#^data_directory.*#data_directory = '${var.mount_path}/postgresql'#\" \"$$CONF\" || echo \"data_directory = '${var.mount_path}/postgresql'\" >> \"$$CONF\"
        grep -q \"^listen_addresses\" \"$$CONF\" && sed -i \"s#^listen_addresses.*#listen_addresses = '*'#\" \"$$CONF\" || echo \"listen_addresses = '*'\" >> \"$$CONF\"

        grep -q \"${var.app_subnet_cidr}\" \"$$HBA\" || echo \"host all all ${var.app_subnet_cidr} md5\" >> \"$$HBA\"

        systemctl start postgresql

        sudo -u postgres psql -tc \"SELECT 1 FROM pg_roles WHERE rolname='${var.db_user}'\" | grep -q 1 || sudo -u postgres psql -c \"CREATE USER ${var.db_user} WITH PASSWORD '${var.db_password}';\"
        sudo -u postgres psql -tc \"SELECT 1 FROM pg_database WHERE datname='${var.db_name}'\" | grep -q 1 || sudo -u postgres psql -c \"CREATE DATABASE ${var.db_name} OWNER ${var.db_user};\"
      "

  CLOUDINIT
}


locals {
  app_cloud_init = <<-CLOUDINIT
  #cloud-config
  package_update: true

  runcmd:
    - bash -lc "set -e
        apt-get update
        apt-get install -y ca-certificates curl gnupg
        install -m 0755 -d /etc/apt/keyrings
        curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
        chmod a+r /etc/apt/keyrings/docker.gpg
        echo 'deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable' > /etc/apt/sources.list.d/docker.list
        apt-get update
        apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
        systemctl enable --now docker
        groupadd -f docker
        usermod -aG docker ${var.admin_username}
      "

  CLOUDINIT
}


