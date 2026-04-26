#!/bin/bash

set -e 

WORKSPACE_DIR=$(cd `dirname $0`/..;pwd)
if [ -f ${WORKSPACE_DIR}/.env ]; then
  source ${WORKSPACE_DIR}/.env
fi

if [ -z "$1" ]; then
  echo "USAGE: $(basename $0) [cfn-stack-name]"
  exit 1
fi

TEMPLATE_FILE=${WORKSPACE_DIR}/cfn-templates/$1.cfn
if [ ! -f ${TEMPLATE_FILE} ]; then
  echo "USAGE: $(basename $0) [cfn-stack-name]"
  echo "cfn template \"${1}\" is not found."
  exit 1
fi


${WORKSPACE_DIR}/scripts/sync-templates.sh

STACK_NAME="${PROJECT_ID}-${1}"
TEMPLATE_URL=https://${CFN_TEMPLATES_BUCKET}.s3.ap-northeast-1.amazonaws.com/cfn-templates/${1}.cfn
CHANGESET_NAME="${STACK_NAME}-$(date +%s)"

if aws cloudformation list-stacks --output yaml --query 'StackSummaries[*].StackName' --no-cli-pager | grep ${STACK_NAME} >/dev/null; then
  CHANGESET_TYPE=UPDATE
else
  CHANGESET_TYPE=CREATE
fi

echo "StackName: ${STACK_NAME}"
echo "TemplateUrl: ${TEMPLATE_URL}"
echo "ChageSetType: ${CHANGESET_TYPE}"
echo "ChangesetName: ${CHANGESET_NAME}"

aws cloudformation create-change-set \
  --stack-name ${STACK_NAME} \
  --template-url ${TEMPLATE_URL} \
  --change-set-name ${CHANGESET_NAME} \
  --change-set-type ${CHANGESET_TYPE} \
  --capabilities CAPABILITY_NAMED_IAM \
  --tags "Key=awsstudy:project-id,Value=${PROJECT_ID}" "Key=awsApplication,Value=${AWS_APPLICATION_ARN}" \
  --output json \
  --no-cli-pager
