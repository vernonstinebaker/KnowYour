import requests
import os
from urllib.parse import urlparse

# Configuration
ACCESS_KEY = input("Enter your Unsplash Access Key: ").strip()
QUERY = "professional headshot"  # You can change this, e.g., "business portrait"
ORIENTATION = "portrait"
PER_PAGE = 30  # Max allowed
TARGET_COUNT = 50
OUTPUT_DIR = "headshots"

# Create output directory
os.makedirs(OUTPUT_DIR, exist_ok=True)

# API base URL
BASE_URL = "https://api.unsplash.com"

# Headers for auth
headers = {
    "Authorization": f"Client-ID {ACCESS_KEY}"
}

def download_photo(photo_id, index):
    """Download a single photo using the proper Unsplash download flow."""
    # Step 1: Trigger download to get the tracked URL
    download_url = f"{BASE_URL}/photos/{photo_id}/download"
    response = requests.get(download_url, headers=headers)
    if response.status_code != 200:
        print(f"Failed to trigger download for {photo_id}: {response.status_code}")
        return False
    
    # Step 2: Get the actual image URL from response
    download_data = response.json()
    image_url = download_data.get("url")
    if not image_url:
        print(f"No download URL for {photo_id}")
        return False
    
    # Step 3: Download the image (use 'regular' size by appending params if needed)
    # Unsplash download URLs already point to full res; we can modify for 'regular' size
    parsed = urlparse(image_url)
    query_params = parsed.query + "&w=1080&fit=max"  # Common headshot size: 1080px wide, max fit
    sized_url = f"{parsed.scheme}://{parsed.netloc}{parsed.path}?{query_params}"
    
    img_response = requests.get(sized_url)
    if img_response.status_code == 200:
        filename = f"{OUTPUT_DIR}/headshot_{index:03d}.jpg"
        with open(filename, "wb") as f:
            f.write(img_response.content)
        print(f"Downloaded: {filename}")
        return True
    else:
        print(f"Failed to download image for {photo_id}: {img_response.status_code}")
        return False

# Main loop: Search and download
downloaded_count = 0
page = 1

while downloaded_count < TARGET_COUNT:
    # Search endpoint
    search_params = {
        "query": QUERY,
        "page": page,
        "per_page": PER_PAGE,
        "orientation": ORIENTATION
    }
    search_url = f"{BASE_URL}/search/photos"
    
    response = requests.get(search_url, headers=headers, params=search_params)
    if response.status_code != 200:
        print(f"Search failed on page {page}: {response.status_code}")
        break
    
    data = response.json()
    photos = data.get("results", [])
    
    if not photos:
        print("No more photos found.")
        break
    
    # Download up to PER_PAGE photos from this page
    for i, photo in enumerate(photos):
        if downloaded_count >= TARGET_COUNT:
            break
        photo_id = photo["id"]
        if download_photo(photo_id, downloaded_count + 1):
            downloaded_count += 1
    
    page += 1
    print(f"Downloaded {downloaded_count} so far...")

print(f"Script complete! Downloaded {downloaded_count} headshots to '{OUTPUT_DIR}/'.")
