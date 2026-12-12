"""Handler for the demo function. No AWS SDK call, so it needs no extra layer."""

import json
import os


def handler(event, context):
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(
            {
                "message": "hello from the terraform-managed lambda",
                "bucket": os.environ.get("BUCKET_NAME", ""),
                "request_id": getattr(context, "aws_request_id", None),
            }
        ),
    }
