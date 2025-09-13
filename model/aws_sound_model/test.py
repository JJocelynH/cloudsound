import boto3
import base64

# AWS Rekognition setup
region = "us-east-2"  # Change this to your region
project_version_arn = "arn:aws:rekognition:us-east-2:686255955940:project/Image_detect_ML/version/Image_detect_ML.2025-02-06T17.55.38/1738882538849"

# Load image and encode to Base64
image_path = "machine_datasets/test/window_knock/tapping2_win6_aug1.png"

with open(image_path, "rb") as image_file:
    image_bytes = image_file.read()

# Initialize Rekognition client
rekognition = boto3.client("rekognition", region_name=region)

# Call AWS Rekognition API
response = rekognition.detect_custom_labels(
    ProjectVersionArn=project_version_arn,
    Image={"Bytes": image_bytes}
)

# Print results
print("Detected Labels:")
for label in response["CustomLabels"]:
    print(f"- {label['Name']} (Confidence: {label['Confidence']:.2f}%)")
