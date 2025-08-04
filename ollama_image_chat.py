import base64
import requests

# Path to your image
image_path = "sample.jpg"
  # ← Replace with your image path

# Load image and encode to base64
with open(image_path, "rb") as img_file:
    image_base64 = base64.b64encode(img_file.read()).decode("utf-8")

# Prepare the request payload
payload = {
    "model": "llava:7b",  # or "gemma:7b" if you're using a text-only model
    "prompt": "Describe the image",
    "images": [image_base64]
}

# Make the API call to Ollama running locally
response = requests.post("http://localhost:11434/api/generate", json=payload)

# Print the result
print(response.json()["response"])
