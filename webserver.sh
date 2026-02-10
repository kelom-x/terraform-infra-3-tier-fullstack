#!/bin/bash -xe

# Update and install dependencies
yum update -y
yum install -y awscli git nodejs npm amazon-ssm-agent

systemctl enable --now amazon-ssm-agent

# Install PM2 globally (for all users)
npm install -g pm2 serve

# Switch to ec2-user for app deployments
su - ec2-user <<'EOF'

# Retrieve GitHub token
TOKEN=$(aws ssm get-parameter --name "/github/token" --with-decryption --query "Parameter.Value" --output text --region us-east-1)

# Export vars for bucket access
export AWS_DEFAULT_REGION=${aws_region}
export new_corp_BUCKET=${new_corp_bucket}
export new_corp_ASSETS=${new_corp_assets}

# Deployment function
deploy_app() {
  local repo_name=$1
  local port=$2

  if [ -d "$repo_name" ]; then
    cd $repo_name && git pull
  else
    git clone https://Kelom-x:$TOKEN@github.com/new_corp/$repo_name.git
    cd $repo_name
    aws s3 cp s3://$new_corp_BUCKET/$new_corp_ASSETS.$repo_name.env .env
  fi

  npm install --force
  npm run build
  pm2 delete $repo_name || true
  pm2 start "serve -s build -l $port" --name $repo_name
  cd ..
}

# Deploy frontend apps
cd /home/ec2-user
deploy_app "cr-new_corp-desktop" 3000 &
deploy_app "cr-new_corp-mobile-apk" 3003 &
deploy_app "cr-new_corp-apk-admin" 3004 &

# Deploy dash-api (port 3001)
if [ -d "dash-api" ]; then
  cd dash-api && git pull
else
  git clone https://Kelom-x:$TOKEN@github.com/new_corp/dash-api.git
  cd dash-api
  aws s3 cp s3://$new_corp_BUCKET/$new_corp_ASSETS.dash-api.env .env
fi

npm install --force
pm2 delete dash-api || true
pm2 start "npm run start" --name dash-api -- --port=3001


cd /home/ec2-user
# Deploy proxy (port 3002)
if [ -d "dash-proxy" ]; then
  cd dash-proxy && git pull
else
  git clone https://Kelom-x:$TOKEN@github.com/new_corp/dash-proxy.git
  cd dash-proxy
  aws s3 cp s3://$new_corp_BUCKET/$new_corp_ASSETS.dash-proxy.env .env
fi

npm install --force
pm2 delete dash-proxy || true
pm2 start "npm run start:dev" --name dash-proxy -- --port=3002



EOF

# Enable PM2 to start on boot for ec2-user
su - ec2-user -c "pm2 startup systemd -u ec2-user --hp /home/ec2-user"
su - ec2-user -c "pm2 save"
systemctl enable pm2-ec2-user
systemctl start pm2-ec2-user
