#!/usr/bin/env bash

# Start Livy server (Spark REST backend for SparkMagic)
livy-server start

# Wait for Livy to be ready
sleep 5

# Start JupyterLab
jupyter lab \
    --no-browser \
    --ip=0.0.0.0 \
    --allow-root \
    --ServerApp.root_dir=/home/hadoop/notebooks \
    --ServerApp.token='' \
    --ServerApp.password=''
