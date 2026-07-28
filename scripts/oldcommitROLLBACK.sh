git clone https://$BIT_CREDS_USR:$BIT_CREDS_PSW@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git
cd devops            
git checkout origin/$ROLLBACK_BRANCH_NAME
git fetch origin
git rev-parse HEAD
