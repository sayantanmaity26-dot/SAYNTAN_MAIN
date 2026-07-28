          echo git clone 
          SOURCE_DIRECTORY=`basename https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git .git`
          git clone https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git
           
          cd ${SOURCE_DIRECTORY}
          echo git checkout $LOWER_ENV_BRANCH_NAME
          git checkout $LOWER_ENV_BRANCH_NAME
          git push origin --delete Promotional-$LOWER_ENV_BRANCH_NAME-$BUILD_NUMBER
          echo promotional branch is deleted.
