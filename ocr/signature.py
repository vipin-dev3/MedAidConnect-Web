import cv2
import numpy as np
import logging
import os
from hospitals.models import Doctor

logger = logging.getLogger(__name__)

class SignatureVerifier:
    """
    Step 5: Doctor Signature Verification using OpenCV.
    Compares uploaded document signature with the doctor's stored reference signature.
    """

    @staticmethod
    def verify(uploaded_image, doctor_id):
        """
        Main entry point for signature verification.
        Args:
            uploaded_image: Numpy array of the preprocessed image.
            doctor_id: ID of the doctor to verify against.
        """
        try:
            # 1. Load doctor's stored signature
            doctor = Doctor.objects.get(id=doctor_id)
            if not doctor.signature_image:
                return {"score": 0, "status": "Not Verified", "error": "No reference signature stored"}

            ref_path = doctor.signature_image.path
            img_ref = cv2.imread(ref_path, cv2.IMREAD_GRAYSCALE)
            
            if img_ref is None:
                return {"score": 0, "status": "Not Verified", "error": "Failed to load reference signature"}

            # Ensure uploaded image is grayscale
            if len(uploaded_image.shape) == 3:
                img_uploaded = cv2.cvtColor(uploaded_image, cv2.COLOR_BGR2GRAY)
            else:
                img_uploaded = uploaded_image

            # 2. ORB Feature Matching
            orb = cv2.ORB_create(nfeatures=2000)
            
            kp1, des1 = orb.detectAndCompute(img_ref, None)
            kp2, des2 = orb.detectAndCompute(img_uploaded, None)
            
            if des1 is None or des2 is None:
                return {"score": 0, "status": "Not Verified", "error": "No features detected for matching"}

            # 3. Match descriptors using Brute-Force
            bf = cv2.BFMatcher(cv2.NORM_HAMMING, crossCheck=True)
            matches = bf.match(des1, des2)
            
            # Sort by distance
            matches = sorted(matches, key=lambda x: x.distance)
            
            # Filter 'good' matches
            good_matches = [m for m in matches if m.distance < 50]
            
            # 4. Calculate Similarity Score (%)
            # Use ratio of good matches to total reference keypoints
            match_ratio = (len(good_matches) / len(kp1)) if kp1 else 0
            
            # Heuristic similarity score calculation
            similarity_score = min(match_ratio * 400, 100.0) # Scale ratio to percentage
            
            # Higher threshold for 'Verified' status
            status = "Verified" if similarity_score > 60 else "Not Verified"
            
            return {
                "score": round(similarity_score, 2),
                "status": status,
                "match_count": len(good_matches)
            }

        except Doctor.DoesNotExist:
            return {"score": 0, "status": "Not Verified", "error": "Doctor not found"}
        except Exception as e:
            logger.error(f"Signature Verification Error: {str(e)}")
            return {"score": 0, "status": "Not Verified", "error": str(e)}
