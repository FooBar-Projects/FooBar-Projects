#!/bin/bash

usage() {
	echo "Usage: $0 <project> <service name> <env file>"
}

if [[ "$#" -ne 3 ]]
then
	echo "Error: Incorrect number of arguments" >&2
	usage
	exit 1
fi

project="$1"
service_name="$2"
env_file="$3"

if ! command -v gcloud &>/dev/null
then
	echo "Error: Command 'gcloud' not found. Make sure that the Google Cloud CLI is installed on your system." >&2
	exit 1
fi

cur_account=$(gcloud config get-value account 2>/dev/null)
if [[ "$cur_account" == "" ]]
then
	echo "Error: Not logged into gcloud. Login via 'gcloud auth login'"
	exit 1
fi

gcloud run deploy "$service_name" \
  --project="$project" \
  --source=. \
  --function=Backend \
  --base-image=go127 \
  --region=us-west1 \
  --allow-unauthenticated \
  --env-vars-file="$env_file" \
  --memory=2Gi \
  --cpu=1

res=$?
if [[ "$res" != 0 ]]
then
	exit "$res"
fi
