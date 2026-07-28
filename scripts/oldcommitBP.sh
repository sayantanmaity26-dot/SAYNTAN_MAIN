git clone https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git
cd devops
git checkout origin/$LOWER_ENV_BRANCH_NAME
git fetch origin
git log -n 1 origin/$LOWER_ENV_BRANCH_NAME --pretty=format:'%H'