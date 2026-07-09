import cv2
import numpy as np
import easyocr
from pdf2image import convert_from_path
import os
from django.conf import settings

# Initialize EasyOCR reader globally for English to avoid overhead
_READER = None

def _get_reader():
    global _READER
    if _READER is None:
        _READER = easyocr.Reader(['en'])
    return _READER

class OfflineOCRService:
    def preprocess_image(self, image_path):
        """
        Preprocesses the image using OpenCV to enhance OCR results.
        Includes: Grayscale, Noise Removal, Thresholding, and Deskew.
        """
        img = cv2.imread(image_path)
        if img is None:
            return None

        # 1. Grayscale
        gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

        # 2. Noise Removal (Median Blur)
        denoised = cv2.medianBlur(gray, 3)

        # 3. Thresholding (Otsu's Binarization)
        # Using adaptive thresholding or Otsu's depending on lighting
        thresh = cv2.threshold(denoised, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)[1]

        # 4. Deskew (Rotation correction)
        coords = np.column_stack(np.where(thresh > 0))
        if coords.size == 0:
            return thresh
            
        angle = cv2.minAreaRect(coords)[-1]
        
        # minAreaRect angle logic
        if angle < -45:
            angle = -(90 + angle)
        else:
            angle = -angle

        (h, w) = thresh.shape[:2]
        center = (w // 2, h // 2)
        M = cv2.getRotationMatrix2D(center, angle, 1.0)
        rotated = cv2.warpAffine(thresh, M, (w, h), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)

        return rotated

    def extract_text_from_image(self, image_path):
        """
        Extracts text from an image file using EasyOCR.
        """
        reader = _get_reader()
        # Option A: Use original image (EasyOCR often handles noise well)
        # Option B: Use preprocessed image
        processed_img = self.preprocess_image(image_path)
        
        if processed_img is not None:
            # EasyOCR can take numpy arrays directly
            results = reader.readtext(processed_img, detail=0)
        else:
            results = reader.readtext(image_path, detail=0)
            
        return " ".join(results)

    def extract_text_from_pdf(self, pdf_path):
        """
        Converts PDF pages to images and extracts text from each page.
        """
        try:
            # Convert PDF to list of PIL images
            # Note: poppler must be installed on the system
            images = convert_from_path(pdf_path)
            
            all_text = []
            for i, image in enumerate(images):
                # Save temp image for processing
                temp_img_path = f"{pdf_path}_page_{i}.jpg"
                image.save(temp_img_path, 'JPEG')
                
                text = self.extract_text_from_image(temp_img_path)
                all_text.append(text)
                
                # Cleanup temp image
                if os.path.exists(temp_img_path):
                    os.remove(temp_img_path)
                    
            return "\n".join(all_text)
        except Exception as e:
            return f"PDF Processing Error: {str(e)}"

    def detect_signatures(self, image_path):
        """
        Detects presence of signatures near 'Doctor Signature' or 'Authorized Signatory' labels.
        """
        reader = _get_reader()
        img = cv2.imread(image_path)
        if img is None:
            return {"doctor": False, "signatory": False}

        # Use original image for coordinate-sensitive detection
        results = reader.readtext(image_path) 
        signatures = {"doctor": False, "signatory": False}

        for (bbox, text, prob) in results:
            text_lower = text.lower()
            if "signature" in text_lower or "signatory" in text_lower or "authorized" in text_lower:
                # bbox is [[x0, y0], [x1, y1], [x2, y2], [x3, y3]]
                try:
                    x_start = int(min(p[0] for p in bbox))
                    y_start = int(min(p[1] for p in bbox))
                    x_end = int(max(p[0] for p in bbox))
                    y_end = int(max(p[1] for p in bbox))

                    # Check a box above or right of the text
                    # For standard forms, the signature is often in a box above the label
                    roi_y_start = max(0, y_start - 120)
                    roi_y_end = y_start + 10 # include a bit of the label
                    roi_x_start = max(0, x_start - 50)
                    roi_x_end = min(img.shape[1], x_end + 150)
                    
                    roi = img[roi_y_start:roi_y_end, roi_x_start:roi_x_end]
                    if roi.size > 0:
                        gray_roi = cv2.cvtColor(roi, cv2.COLOR_BGR2GRAY)
                        # Thresholding to find dark pixels (ink) on light background
                        _, binary_roi = cv2.threshold(gray_roi, 180, 255, cv2.THRESH_BINARY_INV)
                        ink_density = np.count_nonzero(binary_roi) / binary_roi.size
                        
                        # If density is high enough, we assume a signature is present
                        if ink_density > 0.02: 
                            if "doctor" in text_lower:
                                signatures["doctor"] = True
                            if "signatory" in text_lower or "authorized" in text_lower:
                                signatures["signatory"] = True
                except Exception:
                    continue

        return signatures

    def get_text(self, file_path):
        """
        Main entry point to get text from either Image or PDF.
        Returns a tuple (text, signatures)
        """
        ext = os.path.splitext(file_path)[1].lower()
        if ext == '.pdf':
            # Simplified for PDF - just extract text for now
            return self.extract_text_from_pdf(file_path), {"doctor": False, "signatory": False}
        else:
            text = self.extract_text_from_image(file_path)
            signatures = self.detect_signatures(file_path)
            return text, signatures
