git clone https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git
cd devops
git checkout origin/Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER
git fetch origin
git log -n 1 origin/Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER --pretty=format:'%H'
#git log -n 1 origin/Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER --pretty=format:'%H'>log.txt
#ls
#cat log.txt

#value=$(<log.txt)
#echo "value is"
#echo "$value"