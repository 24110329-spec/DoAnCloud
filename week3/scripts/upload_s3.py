import os
import boto3

BUCKET = "hpc-mpi-460769032798-us-east-1-an"
PREFIX = "week3/"
SRC_DIR = "/shared/bench_results"

s3 = boto3.client("s3", region_name="us-east-1")
for fname in sorted(os.listdir(SRC_DIR)):
    fpath = os.path.join(SRC_DIR, fname)
    if os.path.isfile(fpath):
        key = PREFIX + fname
        s3.upload_file(fpath, BUCKET, key)
        print(f"Uploaded s3://{BUCKET}/{key}")
