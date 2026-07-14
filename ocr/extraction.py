import logging
import numpy as np
import cv2
from paddleocr import PaddleOCR

logger = logging.getLogger(__name__)

# Initialize PaddleOCR reader globally
_READER = None

def get_reader():
    global _READER
    if _READER is None:
        # PaddleOCR is much more accurate for structured forms/digital docs
        # Note: use_textline_orientation is the new version of use_angle_cls
        # enable_mkldnn=False is necessary due to PIR-oneDNN implementation gap in PaddlePaddle 3.3.0
        _READER = PaddleOCR(use_textline_orientation=True, lang='en', enable_mkldnn=False)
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
            
            # PaddleOCR 3.7.0 requires 3-channel (BGR) images
            # ImagePreprocessor often returns grayscale (1-channel)
            if len(image.shape) == 2:
                image = cv2.cvtColor(image, cv2.COLOR_GRAY2BGR)
            elif len(image.shape) == 3 and image.shape[2] == 4:
                image = cv2.cvtColor(image, cv2.COLOR_BGRA2BGR)
            
            # PaddleOCR extraction (cls=True moved to constructor as use_angle_cls=True)
            result = reader.ocr(image)
            
            extracted_blocks = []
            total_confidence = 0
            count = 0
            
            # PaddleOCR 3.7.0+ returns a list of dictionary-like OCRResult objects
            # Legacy PaddleOCR returns a list of lists: [[[bbox], [text, confidence]], ...]
            if result and isinstance(result, list) and len(result) > 0:
                res_obj = result[0]
                
                # Check for new structured format (PaddleX / PaddleOCR 3.x)
                if hasattr(res_obj, 'get') and 'rec_texts' in res_obj:
                    texts = res_obj.get('rec_texts', [])
                    scores = res_obj.get('rec_scores', [])
                    boxes = res_obj.get('dt_polys', [])
                    
                    for text, score, box in zip(texts, scores, boxes):
                        try:
                            extracted_blocks.append({
                                'text': text,
                                'confidence': float(score),
                                'bbox': [[int(point[0]), int(point[1])] for point in box]
                            })
                            total_confidence += score
                            count += 1
                        except Exception:
                            continue
                
                # Fallback to legacy nested list format
                elif isinstance(res_obj, list):
                    for line in res_obj:
                        try:
                            if not line or len(line) < 2:
                                continue
                                
                            bbox = line[0]
                            text_data = line[1]
                            
                            if not text_data or len(text_data) < 2:
                                continue
                                
                            text = text_data[0]
                            confidence = text_data[1]
                            
                            extracted_blocks.append({
                                'text': text,
                                'confidence': float(confidence),
                                'bbox': [[int(point[0]), int(point[1])] for point in bbox]
                            })
                            total_confidence += confidence
                            count += 1
                        except Exception:
                            continue

            avg_confidence = (total_confidence / count) * 100 if count > 0 else 0
            
            return extracted_blocks, round(avg_confidence, 2)

        except Exception as e:
            logger.error(f"Extraction Error: {str(e)}")
            raise
