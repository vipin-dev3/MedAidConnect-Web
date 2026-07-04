import cv2
import numpy as np
import os
from django.conf import settings
from .models import OCRResult
from hospitals.models import Doctor

class VerificationService:
    @staticmethod
    def compare_fields(ocr_data, form_data):
        """
        Step 5: Compare OCR results with the Emergency Form data.
        Returns matched fields, missing fields, and a basic confidence score.
        """
        results = {
            "matched_fields": [],
            "missing_fields": [],
            "field_scores": {}
        }
        
        # Fields to compare
        comparison_map = {
            "patient_name": "patient_name",
            "bill_amount": "amount_needed"
        }
        
        match_count = 0
        total_checks = len(comparison_map)
        
        for ocr_key, form_key in comparison_map.items():
            ocr_val = str(ocr_data.get(ocr_key, "")).lower().strip()
            form_val = str(form_data.get(form_key, "")).lower().strip()
            
            # Simple containment or equality check
            if ocr_val and form_val and (ocr_val in form_val or form_val in ocr_val):
                results["matched_fields"].append(form_key)
                results["field_scores"][form_key] = 1.0
                match_count += 1
            else:
                results["missing_fields"].append(form_key)
                results["field_scores"][form_key] = 0.0
                
        results["ocr_match_percentage"] = (match_count / total_checks) * 100 if total_checks > 0 else 0
        return results

    @staticmethod
    def verify_signature(uploaded_image_path, doctor_id):
        """
        Step 6: Offline Signature Verification using ORB Feature Matching.
        NO Deep Learning. NO Paid API.
        """
        try:
            doctor = Doctor.objects.get(id=doctor_id)
            if not doctor.signature_image:
                return {"score": 0, "status": "Rejected", "error": "No reference signature"}
            
            ref_path = doctor.signature_image.path
            
            # Load images in grayscale
            img1 = cv2.imread(ref_path, cv2.IMREAD_GRAYSCALE)
            img2 = cv2.imread(uploaded_image_path, cv2.IMREAD_GRAYSCALE)
            
            if img1 is None or img2 is None:
                return {"score": 0, "status": "Rejected", "error": "Image loading failed"}

            # Initialize ORB detector
            orb = cv2.ORB_create(nfeatures=1000)
            
            # Find keypoints and descriptors
            kp1, des1 = orb.detectAndCompute(img1, None)
            kp2, des2 = orb.detectAndCompute(img2, None)
            
            if des1 is None or des2 is None:
                return {"score": 0, "status": "Rejected", "error": "No features found"}

            # Create Brute-Force Matcher object
            bf = cv2.BFMatcher(cv2.NORM_HAMMING, crossCheck=True)
            
            # Match descriptors
            matches = bf.match(des1, des2)
            
            # Sort them in the order of their distance
            matches = sorted(matches, key=lambda x: x.distance)
            
            # Calculate similarity score based on good matches
            # A simple heuristic: ratio of matches to total keypoints
            good_matches = [m for m in matches if m.distance < 50]
            score = (len(good_matches) / max(len(kp1), len(kp2))) * 100
            
            # Cap at 100
            score = min(score * 2, 100.0) # Multiplier to normalize typical ORB match rates
            
            status = "Verified" if score > 40 else "Rejected" # 40% threshold for ORB
            
            return {
                "score": round(score, 2),
                "status": status,
                "match_count": len(good_matches)
            }
        except Exception as e:
            return {"score": 0, "status": "Rejected", "error": str(e)}
