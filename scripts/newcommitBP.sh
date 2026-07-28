git clone https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git
cd devops
git checkout origin/Promotional-$LOWER_ENV_BRANCH_NAME-$BUILD_NUMBER
git fetch origin
git log -n 1 origin/Promotional-$LOWER_ENV_BRANCH_NAME-$BUILD_NUMBER --pretty=format:'%H'