import os
import sys
from pdf2image import convert_from_path
import easyocr
import cv2
import numpy as np

def test_poppler():
    print("--- Testing Poppler ---")
    poppler_path = r"C:\poppler-26.02.0\Library\bin"
    # We'll just check if we can initialize the logic
    try:
        # Check if the path exists
        if os.path.exists(poppler_path):
            print(f"Poppler path exists: {poppler_path}")
            # Try to run pdfinfo via subprocess as a final check
            import subprocess
            res = subprocess.run([os.path.join(poppler_path, "pdfinfo.exe"), "-v"], capture_output=True, text=True)
            print(f"Poppler Command Test: {res.stdout.strip()}")
        else:
            print(f"Poppler path NOT found: {poppler_path}")
    except Exception as e:
        print(f"Poppler Test Error: {e}")

def test_easyocr():
    print("\n--- Testing EasyOCR ---")
    try:
        reader = easyocr.Reader(['en'], gpu=False) # GPU=False for reliability in verification
        print("EasyOCR Reader initialized successfully.")
        
        # Create a dummy image to test readtext
        dummy_img = np.zeros((100, 300, 3), dtype=np.uint8)
        cv2.putText(dummy_img, "MedAid Test", (20, 50), cv2.FONT_HERSHEY_SIMPLEX, 1, (255, 255, 255), 2)
        cv2.imwrite("dummy_test.png", dummy_img)
        
        result = reader.readtext("dummy_test.png", detail=0)
        print(f"EasyOCR Result on dummy image: {result}")
        
        if "MedAid" in " ".join(result) or "Test" in " ".join(result):
            print("EasyOCR is working correctly.")
        
        os.remove("dummy_test.png")
    except Exception as e:
        print(f"EasyOCR Test Error: {e}")

if __name__ == "__main__":
    test_poppler()
    test_easyocr()
