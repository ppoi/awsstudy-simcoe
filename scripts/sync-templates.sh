#!/bin/bash

set -e

WORKSPACE_DIR=$(cd `dirname $0`/..;pwd)
if [ -f ${WORKSPACE_DIR}/.env ]; then
  source ${WORKSPACE_DIR}/.env
fi
echo "TemplateBucket: ${CFN_TEMPLATES_BUCKET}"
aws s3 sync ${WORKSPACE_DIR}/cfn-templates s3://${CFN_TEMPLATES_BUCKET}/cfn-templates --delete
