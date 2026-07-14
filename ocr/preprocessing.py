import cv2
import numpy as np
import logging
import os

logger = logging.getLogger(__name__)

class ImagePreprocessor:
    """
    Step 1: OpenCV Image Preprocessing
    Includes: grayscale, denoising, contrast enhancement, deskewing, sharpening, and border cropping.
    """
    
    @staticmethod
    def process(image_path, output_path=None):
        """
        Main entry point for image preprocessing.
        Optimized for clean digital documents: Grayscale + Sharpening only.
        """
        try:
            img = cv2.imread(image_path)
            if img is None:
                raise ValueError(f"Could not read image at {image_path}")

            # 1. Convert to Grayscale
            gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

            # 2. Minimal Preprocessing (Bypass Denoising, CLAHE, Deskew, Crop)
            # These steps were previously causing header/footer loss or image clipping.
            
            # Basic Upscale if needed for small images
            h, w = gray.shape[:2]
            if w < 1200:
                scale = 1500 / w
                gray = cv2.resize(gray, None, fx=scale, fy=scale, interpolation=cv2.INTER_CUBIC)

            # 3. Subtle Sharpening to assist OCR engine
            kernel = np.array([[-1, -1, -1], [-1, 9, -1], [-1, -1, -1]])
            final_image = cv2.filter2D(gray, -1, kernel)

            if output_path:
                cv2.imwrite(output_path, final_image)
                return output_path
            
            return final_image

        except Exception as e:
            logger.error(f"Preprocessing Error: {str(e)}")
            raise

    @staticmethod
    def _deskew(image):
        """
        Corrects image rotation using minAreaRect.
        """
        # Threshold to find text regions
        thresh = cv2.threshold(image, 0, 255, cv2.THRESH_BINARY_INV + cv2.THRESH_OTSU)[1]
        
        # Find all white pixels (which were black text)
        coords = np.column_stack(np.where(thresh > 0))
        if coords.size == 0:
            return image
            
        angle = cv2.minAreaRect(coords)[-1]
        
        # Handle OpenCV's angle conventions
        if angle < -45:
            angle = -(90 + angle)
        else:
            angle = -angle

        (h, w) = image.shape[:2]
        center = (w // 2, h // 2)
        M = cv2.getRotationMatrix2D(center, angle, 1.0)
        rotated = cv2.warpAffine(image, M, (w, h), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
        
        return rotated

    @staticmethod
    def _crop_borders(image):
        """
        Crops excess white space from borders.
        """
        # Use Otsu's threshold to handle variable lighting better than fixed threshold
        _, thresh = cv2.threshold(image, 0, 255, cv2.THRESH_BINARY_INV + cv2.THRESH_OTSU)
        
        # Find contours
        contours, _ = cv2.findContours(thresh, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        
        if not contours:
            return image

        # Find extreme coordinates
        min_x, min_y = image.shape[1], image.shape[0]
        max_x, max_y = 0, 0
        
        found_content = False
        for cnt in contours:
            x, y, w, h = cv2.boundingRect(cnt)
            if w > 5 and h > 5: # Lowered noise filter to catch small text parts
                min_x = min(min_x, x)
                min_y = min(min_y, y)
                max_x = max(max_x, x + w)
                max_y = max(max_y, y + h)
                found_content = True

        if not found_content:
            return image

        # Add a larger padding to ensure edges are not clipped by OCR engine
        padding = 50
        min_x = max(0, min_x - padding)
        min_y = max(0, min_y - padding)
        max_x = min(image.shape[1], max_x + padding)
        max_y = min(image.shape[0], max_y + padding)

        return image[min_y:max_y, min_x:max_x]
