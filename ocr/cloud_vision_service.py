import pytesseract
from PIL import Image

class CloudVisionService:
    """
    Service for OCR extraction. 
    Optimized for MCA project requirements: 100% Free & Local.
    Uses Tesseract OCR instead of paid Cloud APIs.
    """
    def __init__(self):
        pass

    def extract_text_from_image(self, image_path):
        """
        Uses Tesseract for 100% free local OCR.
        """
        print(f"INFO: Running Local Tesseract OCR on {image_path}")
        try:
            # We open the image and convert to string using the local engine
            text = pytesseract.image_to_string(Image.open(image_path))
            return text
        except Exception as e:
            return f"OCR ERROR: {e}. (Make sure Tesseract-OCR is installed on your Windows/Mac system)."
