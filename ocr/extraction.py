import logging
import numpy as np
from paddleocr import PaddleOCR

logger = logging.getLogger(__name__)

# Initialize PaddleOCR reader globally
_READER = None

def get_reader():
    global _READER
    if _READER is None:
        # PaddleOCR is much more accurate for structured forms/digital docs
        # Note: use_textline_orientation is the new version of use_angle_cls
        _READER = PaddleOCR(use_textline_orientation=True, lang='en')
        logger.info("PaddleOCR engine initialized successfully.")
    return _READER

class TextExtractor:
    """
    Step 2: PaddleOCR Extraction
    Reads processed image and extracts text blocks with confidence.
    """
    
    @staticmethod
    def extract(image):
        """
        Extracts all text from a numpy array (image).
        Returns:
            list of dicts: [{'text': str, 'confidence': float, 'bbox': list}]
            float: Average confidence score
        """
        try:
            reader = get_reader()
            
            # PaddleOCR extraction
            result = reader.ocr(image, cls=True)
            
            extracted_blocks = []
            total_confidence = 0
            count = 0
            
            # PaddleOCR result is a list of lists: [[[bbox], [text, confidence]], ...]
            if result and result[0]:
                for line in result[0]:
                    bbox = line[0]
                    text = line[1][0]
                    confidence = line[1][1]
                    
                    extracted_blocks.append({
                        'text': text,
                        'confidence': float(confidence),
                        'bbox': [[int(point[0]), int(point[1])] for point in bbox]
                    })
                    total_confidence += confidence
                    count += 1

            avg_confidence = (total_confidence / count) * 100 if count > 0 else 0
            
            return extracted_blocks, round(avg_confidence, 2)

        except Exception as e:
            logger.error(f"Extraction Error: {str(e)}")
            raise
