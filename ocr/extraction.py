import easyocr
import logging
import numpy as np

logger = logging.getLogger(__name__)

# Initialize EasyOCR reader globally to avoid overhead on every request
_READER = None

def get_reader():
    global _READER
    if _READER is None:
        # gpu=False forces CPU usage for environments without CUDA
        _READER = easyocr.Reader(['en'], gpu=False)
    return _READER

class TextExtractor:
    """
    Step 2: EasyOCR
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
            
            # EasyOCR can take numpy arrays directly
            results = reader.readtext(image)
            
            extracted_blocks = []
            total_confidence = 0
            
            for (bbox, text, confidence) in results:
                extracted_blocks.append({
                    'text': text,
                    'confidence': float(confidence),
                    'bbox': [list(map(int, point)) for p in bbox for point in [p]] # Flatten bbox
                })
                total_confidence += confidence

            avg_confidence = (total_confidence / len(results)) * 100 if results else 0
            
            return extracted_blocks, round(avg_confidence, 2)

        except Exception as e:
            logger.error(f"Extraction Error: {str(e)}")
            raise
