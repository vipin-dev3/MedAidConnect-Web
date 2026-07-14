import easyocr
import logging
import numpy as np

logger = logging.getLogger(__name__)

# Initialize EasyOCR reader globally to avoid overhead on every request
_READER = None

def get_reader():
    global _READER
    if _READER is None:
        import torch
        use_gpu = torch.cuda.is_available()
        # Automatically use GPU if CUDA is available
        _READER = easyocr.Reader(['en'], gpu=use_gpu)
        if use_gpu:
            logger.info("EasyOCR initialized with GPU acceleration.")
        else:
            logger.warning("EasyOCR initialized on CPU. GPU not detected or CUDA not installed.")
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
                    'bbox': [[int(point[0]), int(point[1])] for point in bbox]
                })
                total_confidence += confidence

            avg_confidence = (total_confidence / len(results)) * 100 if results else 0
            
            return extracted_blocks, round(avg_confidence, 2)

        except Exception as e:
            logger.error(f"Extraction Error: {str(e)}")
            raise
