#!/bin/bash
set -e

# Update and install PostgreSQL
sudo yum update -y
sudo dnf install postgresql17 postgresql17-server -y

# Initialize DB
sudo /usr/bin/postgresql-setup --initdb

PGDATA="/var/lib/pgsql/data"


# Configure pg_hba.conf to enforce password auth
cat <<EOF > /var/lib/pgsql/data/pg_hba.conf
local   all             all                                     trust
host    all             all             127.0.0.1/32            md5
host    all             all             ::1/128                 md5
host    all             all             0.0.0.0/0               md5
EOF

# Allow external connections
sudo sed -i "s/^#listen_addresses =.*/listen_addresses = '*'/" /var/lib/pgsql/data/postgresql.conf

# Enable + start service
sudo systemctl enable postgresql
sudo systemctl restart postgresql

sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'StrongPassword123';"
sudo -u postgres psql -c "REVOKE ALL ON SCHEMA public FROM PUBLIC;"
sudo -u postgres psql -c "REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;"
sudo -u postgres psql -c "REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC;"
sudo -u postgres psql -c "CREATE ROLE pgbouncer_authenticator WITH LOGIN PASSWORD 'auth_secret';"
sudo -u postgres psql -d postgres -c "GRANT USAGE ON SCHEMA public TO pgbouncer_authenticator;"
sudo -u postgres psql -d postgres -c "GRANT SELECT ON pg_shadow TO pgbouncer_authenticator;"

sudo -u postgres psql -d postgres -c "CREATE USER dash_ro WITH PASSWORD 'dash_ro!';"
sudo -u postgres psql -d postgres -c "GRANT CONNECT ON DATABASE postgres TO dash_ro;"
sudo -u postgres psql -d postgres -c "GRANT USAGE ON SCHEMA public TO dash_ro;"
sudo -u postgres psql -d postgres -c "GRANT SELECT ON ALL TABLES IN SCHEMA public TO dash_ro;"
sudo -u postgres psql -d postgres -c "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO dash_ro;"



sudo sed -i 's/^local.*trust/local   all             all                                     md5/' $PGDATA/pg_hba.conf
sudo systemctl restart postgresql

echo "PostgreSQL setup complete. Password set for user postgres."


cd /tmp
sudo dnf install -y https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/linux_amd64/amazon-ssm-agent.rpm
sudo systemctl enable amazon-ssm-agent
sudo systemctl start amazon-ssm-agent

