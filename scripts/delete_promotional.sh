          echo git clone 
          SOURCE_DIRECTORY=`basename https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git .git`
          git clone https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git
           
          cd ${SOURCE_DIRECTORY}
          echo git checkout $DESTINATION_BRANCH_NAME
          git checkout $DESTINATION_BRANCH_NAME
          git push origin --delete Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER
          echo promotional branch is deleted.
