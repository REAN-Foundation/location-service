#!/bin/bash

# Fetch the config file from S3 only when a bucket is configured.
# Environment variables set on the pod take priority over values in this file.
if [ -n "$S3_CONFIG_BUCKET" ]; then
    aws s3 cp "s3://$S3_CONFIG_BUCKET/$S3_CONFIG_PATH/env.config" /app/.env
fi

cd /app
exec pm2-runtime src/index.js
