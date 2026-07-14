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
        """
        try:
            img = cv2.imread(image_path)
            if img is None:
                raise ValueError(f"Could not read image at {image_path}")

            # 1. Convert to Grayscale
            gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

            # 2. Remove Noise (Denoise) - Slightly reduced to preserve character edges
            denoised = cv2.fastNlMeansDenoising(gray, None, 7, 7, 21)

            # 3. Increase Contrast (CLAHE)
            clahe = cv2.createCLAHE(clipLimit=2.0, tileGridSize=(8, 8))
            contrast = clahe.apply(denoised)

            # 4. Upscale if image is small (EasyOCR performs better on larger text)
            h, w = contrast.shape[:2]
            if w < 1200:
                scale = 1500 / w
                contrast = cv2.resize(contrast, None, fx=scale, fy=scale, interpolation=cv2.INTER_CUBIC)

            # 5. Deskew
            deskewed = ImagePreprocessor._deskew(contrast)

            # 6. Sharpen Image (Subtle)
            kernel = np.array([[-1, -1, -1], [-1, 9, -1], [-1, -1, -1]])
            sharpened = cv2.filter2D(deskewed, -1, kernel)

            # 7. Crop Borders
            cropped = ImagePreprocessor._crop_borders(sharpened)

            if output_path:
                cv2.imwrite(output_path, cropped)
                return output_path
            
            return cropped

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
        # Threshold to invert (text becomes white)
        _, thresh = cv2.threshold(image, 200, 255, cv2.THRESH_BINARY_INV)
        
        # Find contours
        contours, _ = cv2.findContours(thresh, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        
        if not contours:
            return image

        # Filter out very small contours and find extreme coordinates
        idx = 0
        min_x, min_y = image.shape[1], image.shape[0]
        max_x, max_y = 0, 0
        
        for cnt in contours:
            x, y, w, h = cv2.boundingRect(cnt)
            if w > 10 and h > 10: # Filter noise
                min_x = min(min_x, x)
                min_y = min(min_y, y)
                max_x = max(max_x, x + w)
                max_y = max(max_y, y + h)

        # Add a small padding
        padding = 10
        min_x = max(0, min_x - padding)
        min_y = max(0, min_y - padding)
        max_x = min(image.shape[1], max_x + padding)
        max_y = min(image.shape[0], max_y + padding)

        return image[min_y:max_y, min_x:max_x]
