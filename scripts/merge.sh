          echo git clone 
          SOURCE_DIRECTORY=`basename https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git .git`
          git clone https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git
           
          cd ${SOURCE_DIRECTORY}
          echo git fetch origin
          git fetch origin
          #git remote set-url origin 
          
          echo git checkout $DESTINATION_BRANCH_NAME
          git checkout $DESTINATION_BRANCH_NAME
          
          #git config --global user.email "Dwaipayan.Deb@cognizant.com"
		  #git config --global user.name "Dwaipayan Deb"
          git config --global user.email "ARJUN.ACHARYA@nestle.com"
          git config --global user.name "ARJUN ACHARYA"
          
          exec_merge_cmd()
          {
            $1
            return_code=$?
            if [ $return_code -ne 0 ] ; then
              exit 1
            fi
          }
          echo git merge origin/Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER
          exec_merge_cmd "git merge --no-ff origin/Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER"
          exec_push_cmd()
          {
            $1
            return_code=$?
            if [ $return_code -ne 0 ] ; then
              exit 1
            fi
          }
          echo git push origin $DESTINATION_BRANCH_NAME
          exec_push_cmd "git push origin $DESTINATION_BRANCH_NAME"

          echo Cloned Repo Deletion
          cd ..
          if [ -d "${SOURCE_DIRECTORY}" ]; then
  			     rm -rf ${SOURCE_DIRECTORY} || true
  			     echo "Deleted Cloned repo"
			    fi
