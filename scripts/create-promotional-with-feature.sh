#!/bin/bash
SOURCE_REPO_URL="https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git"
echo "-------------------------------------------------------------------------"
echo $USERNAME
echo $SOURCE_REPO_URL

echo "Feature branches to be include : $FEATURE_BRANCHES_TO_BE_INCLUDED"
delimiter=","
strLen=${#FEATURE_BRANCHES_TO_BE_INCLUDED}
dLen=${#delimiter}

i=0
wordLen=0
strP=0
includeFeature=()
while [ $i -lt $strLen ]; do
  if [ $delimiter == ${FEATURE_BRANCHES_TO_BE_INCLUDED:$i:$dLen} ]; then
      includeFeature+=(${FEATURE_BRANCHES_TO_BE_INCLUDED:strP:$wordLen})
      strP=$(( i + dLen ))
      wordLen=0
      i=$(( i + dLen ))
  fi
  i=$(( i + 1 ))
  wordLen=$(( wordLen + 1 ))
done
includeFeature+=(${FEATURE_BRANCHES_TO_BE_INCLUDED:strP:$wordLen})
echo "All feature branches to be included: "
echo ${includeFeature[@]}

if [[ "$FEATURE_BRANCHES_TO_BE_INCLUDED" = '' || "$FEATURE_BRANCHES_TO_BE_INCLUDED" = Null ]]; then
    echo "******************* Enter a valid feature branch **********************"
    exit 1
fi

SOURCE_DIRECTORY=`basename https://$USERNAME:$PASSWORD@dsu-bitbucket.nestle.biz/scm/ncpsl/devops.git .git`

echo git clone 
git clone ${SOURCE_REPO_URL}

echo cd ${SOURCE_DIRECTORY} 
cd ${SOURCE_DIRECTORY}

#git config --global user.email "Dwaipayan.Deb@cognizant.com"
#git config --global user.name "Dwaipayan Deb"
git config --global user.email "ARJUN.ACHARYA@nestle.com"
git config --global user.name "ARJUN ACHARYA"
#git config --global user.email "SAYANTAN.MAITY@nestle.com"
#git config --global user.name "SAYANTAN MAITY"


echo git fetch origin
git fetch origin

destination_exists=$(git ls-remote --heads origin $DESTINATION_BRANCH_NAME | wc -l)
          
if [ $destination_exists == 0 ]; then
  echo "*************  No $DESTINATION_BRANCH_NAME branch exists  *************"
  exit 1
fi

echo "-------------------------------------------------------------------------"

echo git checkout $DESTINATION_BRANCH_NAME
git checkout $DESTINATION_BRANCH_NAME
            
echo git checkout -b Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER $DESTINATION_BRANCH_NAME
git checkout -b Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER $DESTINATION_BRANCH_NAME

git checkout Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER
            
#declare -n includeFeature1="$1" reverseFeature="$2"
declare -n includeFeature1="$1" reverseFeature="$2"
for i in "${includeFeature[@]}";
do
    reverseFeature=("$i" "${reverseFeature[@]}")
done

echo ${reverseFeature[@]}

for FEATURE_BRANCH in "${reverseFeature[@]}";
do 
    echo $FEATURE_BRANCH
    
    git checkout Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER
    
    #git config --global user.email "Dwaipayan.Deb@cognizant.com"
    #git config --global user.name "Dwaipayan Deb"
    git config --global user.email "ARJUN.ACHARYA@nestle.com"
    git config --global user.name "ARJUN ACHARYA"
    
    exec_cmd()
    {
    echo "$1"
    $1
    return_code=$?
    if [ $return_code -ne 0 ] ; then
      echo "ERROR - $1 failed with $return_code"
      conflicts_exists=0
      while [ $conflicts_exists -eq 0 ]
      do
        echo "grep -lr '<<<<<<<' force-app/ | xargs -d git checkout --theirs"
        grep -lr '<<<<<<<' force-app/ | xargs -d"\n" git checkout --theirs
        grep -lrI '<<<<<<<' force-app/
        conflicts_exists=$?
      done
      git status
      echo git add .
      git add .
      echo git commit -m "resolving merge conflicts"
      git commit -m "resolving merge conflicts"
      echo "*****Conflict Resolved*****"
    else
      echo "No conflict"
    fi
    }
    exec_cmd "git merge --no-ff origin/$FEATURE_BRANCH"
    git push origin Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER
    
    
done
#git push origin Promotional-$DESTINATION_BRANCH_NAME-$BUILD_NUMBER

echo "Delete cloned repository"
cd ..
if [ -d "${SOURCE_DIRECTORY}" ]; then
  rm -rf ${SOURCE_DIRECTORY} || true
  echo "Deleted"
fi
